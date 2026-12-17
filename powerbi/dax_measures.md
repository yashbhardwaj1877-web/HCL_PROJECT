# Power BI DAX Measures

Create a dedicated **Measure Table** (e.g., `_Measures` via **Home ➔ Enter Data**) and store all measures below.
Because `cleaned_student_data` has subject-level grain (one row per student-subject), student-level measures use `VALUES(cleaned_student_data[student_id])` with `AVERAGEX` / `CALCULATE` / `FILTER` so totals remain 100% consistent with Python and Oracle SQL regardless of subject slicers.

---

## 1. Core KPI Measures

### Total Students
Counts unique enrolled students in the active filter context.
```dax
Total Students =
DISTINCTCOUNT(cleaned_student_data[student_id])
```

### Average Marks
Calculates the mean valid subject marks percentage (automatically excludes `Absent` and quarantined `BLANK` marks, matching SQL `AVG(marks_obtained)`).
```dax
Average Marks =
ROUND(
    AVERAGE(cleaned_student_data[subject_percentage]),
    2
)
```

### Appeared Students
Counts unique students who appeared in at least one valid exam (excludes fully absent `AB` students).
```dax
Appeared Students =
CALCULATE(
    DISTINCTCOUNT(cleaned_student_data[student_id]),
    cleaned_student_data[student_grade] <> "AB"
)
```

### Passed Students
Counts unique students with `student_pass_status = "Pass"` (`overall_percentage >= 40` and not fully absent).
```dax
Passed Students =
CALCULATE(
    DISTINCTCOUNT(cleaned_student_data[student_id]),
    cleaned_student_data[student_pass_status] = "Pass"
)
```

### Pass Rate
Percentage of appeared students who passed (consistent with Oracle SQL `Query 7: pass_rate_appeared_pct`).
```dax
Pass Rate =
DIVIDE(
    [Passed Students],
    [Appeared Students],
    0
)
```
*Format as Percentage (`0.00%`).*

### Average Attendance
Computes the mean attendance percentage at **student granularity** (prevents duplicate weighting across subjects).
```dax
Average Attendance =
ROUND(
    AVERAGEX(
        VALUES(cleaned_student_data[student_id]),
        CALCULATE(AVERAGE(cleaned_student_data[attendance_percentage]))
    ),
    2
)
```

### Absent Students
Counts unique students who were **fully absent** across all subjects (`student_grade = "AB"`).
```dax
Absent Students =
CALCULATE(
    DISTINCTCOUNT(cleaned_student_data[student_id]),
    cleaned_student_data[student_grade] = "AB"
)
```

### Students With Any Absence
Optional companion measure counting students who missed at least one exam (fully or partially absent).
```dax
Students With Any Absence =
CALCULATE(
    DISTINCTCOUNT(cleaned_student_data[student_id]),
    cleaned_student_data[exam_status] = "Absent"
)
```

### Topper
Returns the name and overall score of the highest-ranked student(s) in the active filter context.
```dax
Topper =
VAR MaxPct =
    MAXX(
        VALUES(cleaned_student_data[student_id]),
        CALCULATE(MAX(cleaned_student_data[student_overall_percentage]))
    )
VAR TopStudents =
    FILTER(
        SUMMARIZE(
            cleaned_student_data,
            cleaned_student_data[student_id],
            cleaned_student_data[student_name],
            "OverallPct", MAX(cleaned_student_data[student_overall_percentage])
        ),
        [OverallPct] = MaxPct && NOT(ISBLANK([OverallPct]))
    )
RETURN
IF(
    ISBLANK(MaxPct),
    "N/A",
    CONCATENATEX(
        TopStudents,
        cleaned_student_data[student_name] & " (" & FORMAT([OverallPct], "0.00") & "%)",
        ", "
    )
)
```

### Low Attendance Count
Counts unique students whose attendance percentage is strictly below the 75% eligibility threshold.
```dax
Low Attendance Count =
CALCULATE(
    DISTINCTCOUNT(cleaned_student_data[student_id]),
    cleaned_student_data[attendance_status] = "Low Attendance (<75%)"
)
```

---

## 2. Supporting Ranking & Tooltip Measures

### Dynamic Student Rank (DAX)
Computes dense rank dynamically within the active slicer selection (e.g., inside a Department or Semester).
```dax
Dynamic Student Rank =
VAR CurrentPct = MAX(cleaned_student_data[student_overall_percentage])
RETURN
IF(
    ISBLANK(CurrentPct),
    BLANK(),
    RANKX(
        FILTER(
            ALLSELECTED(cleaned_student_data[student_id]),
            NOT(ISBLANK(CALCULATE(MAX(cleaned_student_data[student_overall_percentage]))))
        ),
        CALCULATE(MAX(cleaned_student_data[student_overall_percentage])),
        ,
        DESC,
        DENSE
    )
)
```

### Student Attendance Display
Cleanly formats a student's attendance for Page 4 table and tooltips.
```dax
Student Attendance % =
AVERAGEX(
    VALUES(cleaned_student_data[student_id]),
    CALCULATE(AVERAGE(cleaned_student_data[attendance_percentage]))
)
```
