# Data Quality Report

> **Dataset Provenance:** All datasets are 100% synthetic (generated reproducibly with `seed=42` via `python/data_generation.py`) for academic analytics demonstration.

## 1. Before-and-After Record Summary

| Metric | Before Cleaning (Raw) | After Cleaning | Notes |
|---|---:|---:|---|
| `students_marks.csv` Rows | 605 | 600 | 5 exact duplicate rows removed; 0 unique student-subject rows deleted |
| `attendance.csv` Rows | 124 | 120 | 4 exact duplicate rows removed; 120 unique students retained |
| Unique Students | 120 | 120 | 100% student retention |
| Composite Key Duplicates Remaining | 9 | 0 | Verified unique `(student_id, subject)` and `student_id` keys |
| Absent Exam Rows Retained | 24 | 24 | Retained with `exam_status = 'Absent'` and `marks_obtained = NULL` |
| Fully Absent Students | 4 | 4 | Assigned grade `AB` separately from `F` |
| Low Attendance Students (<75%) | — | 19 | Flagged as `Low Attendance (<75%)` |

## 2. Raw Missing Value Profile (Before Cleaning)

### `students_marks.csv`

| Column | Missing Count |
|---|---:|
| `student_id` | 0 |
| `student_name` | 3 |
| `department` | 2 |
| `semester` | 0 |
| `subject` | 0 |
| `marks_obtained` | 26 |
| `maximum_marks` | 0 |
| `exam_status` | 0 |

### `attendance.csv`

| Column | Missing Count |
|---|---:|
| `student_id` | 0 |
| `total_classes` | 0 |
| `attended_classes` | 2 |
| `attendance_percentage` | 4 |

## 3. Cleaning Decisions & Audit Log

Every data-quality anomaly detected was logged to `datasets/quarantined_records.csv` rather than silently discarded:

| Source Dataset | Issue Type | Count | Cleaning Decision / Action Taken |
|---|---|---:|---|
| `attendance.csv` | `ATTENDANCE_PERCENTAGE_MISMATCH` | 1 | Recalculated attendance_percentage=65.0% |
| `attendance.csv` | `ATTENDANCE_PERCENTAGE_MISMATCH` | 1 | Recalculated attendance_percentage=80.0% |
| `attendance.csv` | `EXACT_DUPLICATE_ROW` | 4 | Removed exact duplicate keeping first occurrence |
| `attendance.csv` | `MISSING_ATTENDANCE_DATA` | 1 | Retained student with NULL attendance; flagged MISSING_ATTENDANCE_QUARANTINED |
| `attendance.csv` | `MISSING_ATTENDANCE_PERCENTAGE` | 1 | Calculated attendance_percentage=100.0% |
| `attendance.csv` | `MISSING_ATTENDANCE_PERCENTAGE` | 1 | Calculated attendance_percentage=80.0% |
| `attendance.csv` | `MISSING_ATTENDANCE_PERCENTAGE` | 1 | Calculated attendance_percentage=81.67% |
| `attendance.csv` | `MISSING_ATTENDED_CLASSES` | 1 | Imputed attended_classes=55 from valid percentage |
| `attendance.csv` | `OUT_OF_RANGE_ATTENDED_CLASSES` | 4 | Nulled invalid attendance; flagged INVALID_ATTENDANCE_QUARANTINED |
| `students_marks.csv` | `ABSENT_WITH_NUMERIC_MARK` | 1 | Cleared numeric mark to NULL; retained row as Absent |
| `students_marks.csv` | `EXACT_DUPLICATE_ROW` | 5 | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `MISSING_DEPARTMENT` | 1 | Imputed from sibling student_id record -> CSE |
| `students_marks.csv` | `MISSING_DEPARTMENT` | 1 | Imputed from sibling student_id record -> IT |
| `students_marks.csv` | `MISSING_MARKS_PRESENT` | 3 | Retained row with NULL marks & flag MISSING_MARKS_QUARANTINED |
| `students_marks.csv` | `MISSING_STUDENT_NAME` | 1 | Imputed from sibling student_id record -> Akash Sharma |
| `students_marks.csv` | `MISSING_STUDENT_NAME` | 1 | Imputed from sibling student_id record -> Ananya Patel |
| `students_marks.csv` | `MISSING_STUDENT_NAME` | 1 | Imputed from sibling student_id record -> Sneha Patel |
| `students_marks.csv` | `OUT_OF_RANGE_MARKS` | 5 | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |

## 4. Detailed Anomaly Records (Quarantine & Repair Trail)

| Source | Student ID | Subject | Raw Value | Issue Type | Action Taken |
|---|---|---|---|---|---|
| `students_marks.csv` | `STU1003` | Discrete Mathematics | `marks=74.0, status=Present` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `STU1026` | Database Management Systems | `marks=82.0, status=Present` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `STU1049` | Analog Circuits | `marks=82.0, status=Present` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `STU1078` | Data Communication | `marks=99.0, status=Present` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `STU1103` | Engineering Thermodynamics | `marks=86.0, status=Present` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `attendance.csv` | `STU1004` | N/A | `attended=45.0/60, pct=75.0` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `attendance.csv` | `STU1036` | N/A | `attended=36.0/60, pct=60.0` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `attendance.csv` | `STU1073` | N/A | `attended=60.0/60, pct=100.0` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `attendance.csv` | `STU1106` | N/A | `attended=28.0/60, pct=46.67` | `EXACT_DUPLICATE_ROW` | Removed exact duplicate keeping first occurrence |
| `students_marks.csv` | `STU1009` | Data Structures | `student_name=NaN` | `MISSING_STUDENT_NAME` | Imputed from sibling student_id record -> Sneha Patel |
| `students_marks.csv` | `STU1052` | Microprocessors & Microcontrollers | `student_name=NaN` | `MISSING_STUDENT_NAME` | Imputed from sibling student_id record -> Akash Sharma |
| `students_marks.csv` | `STU1097` | Strength of Materials | `student_name=NaN` | `MISSING_STUDENT_NAME` | Imputed from sibling student_id record -> Ananya Patel |
| `students_marks.csv` | `STU1022` | Operating Systems | `department=NaN` | `MISSING_DEPARTMENT` | Imputed from sibling student_id record -> CSE |
| `students_marks.csv` | `STU1083` | Data Communication | `department=NaN` | `MISSING_DEPARTMENT` | Imputed from sibling student_id record -> IT |
| `students_marks.csv` | `STU1028` | Database Management Systems | `marks_obtained=0.0 (Absent)` | `ABSENT_WITH_NUMERIC_MARK` | Cleared numeric mark to NULL; retained row as Absent |
| `students_marks.csv` | `STU1019` | Database Management Systems | `marks_obtained=NaN (Present)` | `MISSING_MARKS_PRESENT` | Retained row with NULL marks & flag MISSING_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1069` | Web Technologies | `marks_obtained=NaN (Present)` | `MISSING_MARKS_PRESENT` | Retained row with NULL marks & flag MISSING_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1112` | Metrology & Instrumentation | `marks_obtained=NaN (Present)` | `MISSING_MARKS_PRESENT` | Retained row with NULL marks & flag MISSING_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1018` | Operating Systems | `marks_obtained=-12.0 (max=100)` | `OUT_OF_RANGE_MARKS` | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1033` | Engineering Mathematics III | `marks_obtained=999.0 (max=100)` | `OUT_OF_RANGE_MARKS` | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1048` | Electromagnetic Fields | `marks_obtained=-5.0 (max=100)` | `OUT_OF_RANGE_MARKS` | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1078` | Database Systems | `marks_obtained=108.0 (max=100)` | `OUT_OF_RANGE_MARKS` | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |
| `students_marks.csv` | `STU1108` | Machine Drawing | `marks_obtained=115.0 (max=100)` | `OUT_OF_RANGE_MARKS` | Nulled invalid marks to prevent distortion; flagged INVALID_MARKS_QUARANTINED |
| `attendance.csv` | `STU1007` | N/A | `attended=48.0/60, pct=NaN` | `MISSING_ATTENDANCE_PERCENTAGE` | Calculated attendance_percentage=80.0% |
| `attendance.csv` | `STU1012` | N/A | `attended=48.0/60, raw_pct=85.5` | `ATTENDANCE_PERCENTAGE_MISMATCH` | Recalculated attendance_percentage=80.0% |
| `attendance.csv` | `STU1024` | N/A | `attended=64.0, total=60, pct=106.67` | `OUT_OF_RANGE_ATTENDED_CLASSES` | Nulled invalid attendance; flagged INVALID_ATTENDANCE_QUARANTINED |
| `attendance.csv` | `STU1037` | N/A | `attended=NaN, pct=91.67, total=60` | `MISSING_ATTENDED_CLASSES` | Imputed attended_classes=55 from valid percentage |
| `attendance.csv` | `STU1047` | N/A | `attended=60.0/60, pct=NaN` | `MISSING_ATTENDANCE_PERCENTAGE` | Calculated attendance_percentage=100.0% |
| `attendance.csv` | `STU1054` | N/A | `attended=-4.0, total=60, pct=-6.67` | `OUT_OF_RANGE_ATTENDED_CLASSES` | Nulled invalid attendance; flagged INVALID_ATTENDANCE_QUARANTINED |
| `attendance.csv` | `STU1072` | N/A | `attended=39.0/60, raw_pct=76.0` | `ATTENDANCE_PERCENTAGE_MISMATCH` | Recalculated attendance_percentage=65.0% |
| `attendance.csv` | `STU1084` | N/A | `attended=62.0, total=60, pct=103.33` | `OUT_OF_RANGE_ATTENDED_CLASSES` | Nulled invalid attendance; flagged INVALID_ATTENDANCE_QUARANTINED |
| `attendance.csv` | `STU1087` | N/A | `attended=49.0/60, pct=NaN` | `MISSING_ATTENDANCE_PERCENTAGE` | Calculated attendance_percentage=81.67% |
| `attendance.csv` | `STU1107` | N/A | `attended=NaN, pct=NaN, total=60` | `MISSING_ATTENDANCE_DATA` | Retained student with NULL attendance; flagged MISSING_ATTENDANCE_QUARANTINED |
| `attendance.csv` | `STU1114` | N/A | `attended=-2.0, total=60, pct=-3.33` | `OUT_OF_RANGE_ATTENDED_CLASSES` | Nulled invalid attendance; flagged INVALID_ATTENDANCE_QUARANTINED |

## 5. Key Data Integrity Rules Enforced

1. **No Silent Record Deletion:** Only exact duplicate rows (identical across every column) were deduplicated after logging. All 120 students and all 600 unique student-subject records remain represented.
2. **Absent Student Separation:** Absent exams (`exam_status = 'Absent'`) never have `0` imputed as a score; `marks_obtained` is kept `NULL` so subject averages reflect only attempted exams. Fully absent students receive grade `AB`.
3. **Out-of-Range Quarantine:** Negative marks (`< 0`), marks exceeding `maximum_marks` (`> 100`), negative attendance, and `attended_classes > total_classes` are nulled in analytical columns and flagged (`*_QUARANTINED`) so aggregates remain uncorrupted while preserving full auditability.
4. **Deterministic Repairs:** Missing `student_name` and `department` values were recovered from sibling rows sharing the same `student_id`. Mismatched or missing `attendance_percentage` values with valid `attended_classes` and `total_classes` were recalculated accurately.
