# Power BI Data Model Specification

## 1. Data Source Options

This project supports two seamless Power BI connection modes that produce identical KPI totals:

1. **Direct CSV Mode (Recommended for Quick Setup / Classroom Demo):**
   Import `datasets/cleaned_student_data.csv` into Power BI Desktop as table `cleaned_student_data` (600 rows, 20 columns, 120 unique students across 5 subjects each).
2. **Oracle Database Mode (Enterprise Pipeline):**
   Connect Power BI Desktop via Oracle Client to `STUDENTS`, `MARKS`, and `ATTENDANCE` (or `VW_STUDENT_PERFORMANCE` + `MARKS`).

---

## 2. Table & Column Schema (`cleaned_student_data`)

| Column Name | Power BI Data Type | Grain / Role | Description |
|---|---|---|---|
| `student_id` | Text | Student Key | Unique identifier (`STU1001`–`STU1120`) |
| `student_name` | Text | Attribute | Full student name |
| `department` | Text | Slicer / Dimension | `CSE`, `ECE`, `IT`, `MECH` |
| `semester` | Whole Number | Slicer / Dimension | `3` or `4` (B.Tech Second Year) |
| `subject` | Text | Slicer / Dimension | Subject name |
| `marks_obtained` | Decimal Number | Fact Measure Input | Validated score (`0`–`100`), blank for `Absent` or quarantined rows |
| `maximum_marks` | Whole Number | Fact Measure Input | Maximum marks (`100`) |
| `exam_status` | Text | Status Flag | `Present` or `Absent` |
| `marks_quality_flag` | Text | Audit Flag | `VALID`, `ABSENT`, `INVALID_MARKS_QUARANTINED`, `MISSING_MARKS_QUARANTINED` |
| `subject_percentage` | Decimal Number | Fact Measure Input | Subject score percentage (`0`–`100`) |
| `total_classes` | Whole Number | Attendance Input | Total scheduled classes (`60`) |
| `attended_classes` | Whole Number | Attendance Input | Classes attended (blank if quarantined) |
| `attendance_percentage` | Decimal Number | Attendance Metric | Attendance % (`0`–`100`) |
| `attendance_quality_flag` | Text | Audit Flag | `VALID`, `RECALCULATED`, `IMPUTED`, `*_QUARANTINED` |
| `attendance_status` | Text | Category | `Eligible (>=75%)`, `Low Attendance (<75%)`, `Invalid / Missing` |
| `student_overall_percentage` | Decimal Number | Student Summary | Mean valid percentage across student's appeared exams |
| `student_grade` | Text | Slicer / Grade | `A+`, `A`, `B`, `C`, `D`, `F`, `AB` |
| `student_pass_status` | Text | Status | `Pass`, `Fail`, `Absent` |
| `student_rank` | Whole Number | Ranking | Standard competition rank (`RANK()`, ties skip next rank) |
| `student_dense_rank` | Whole Number | Ranking | Dense rank (`DENSE_RANK()`, no rank gaps) |

---

## 3. Recommended Star-Schema Transformation (Optional in Power Query)

If splitting `cleaned_student_data.csv` into a Star Schema in Power BI (or importing directly from Oracle tables):

```text
STUDENTS (1) ──────< (*) MARKS
   │ (1)
   │
   └──────────────── (1) ATTENDANCE
```

- **Relationship 1:** `STUDENTS[student_id]` (1) ➔ `MARKS[student_id]` (*) — Single cross-filter direction.
- **Relationship 2:** `STUDENTS[student_id]` (1) ➔ `ATTENDANCE[student_id]` (1) — Both/Single direction (`STUDENTS` filters `ATTENDANCE`).
- **Drill-Down Hierarchy:** Create a hierarchy named `Academic Hierarchy` on `Department` ➔ `Semester` ➔ `Subject` ➔ `Student Name` to enable native Power BI drill-down across Pages 2, 3, and 4.

---

## 4. Grade Sort Order Helper

In Power BI, alphabetical sorting places `A` before `A+` and `AB` out of order. Create a calculated column or sort-order column `Grade Sort Order` so grade distribution charts always sort `A+`, `A`, `B`, `C`, `D`, `F`, `AB`:

```dax
Grade Sort Order =
SWITCH(
    cleaned_student_data[student_grade],
    "A+", 1,
    "A",  2,
    "B",  3,
    "C",  4,
    "D",  5,
    "F",  6,
    "AB", 7,
    8
)
```
Select `student_grade` ➔ **Column tools** ➔ **Sort by column** ➔ `Grade Sort Order`.
