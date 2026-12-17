# KPI Definitions & Business Rules

This document defines every KPI used across **Python**, **Oracle SQL / PL/SQL**, and **Power BI** so all three layers report identical metrics.

| # | KPI Name | Business Definition | Exact Formula | Grain / Scope | Edge-Case Handling | Verified Baseline Value |
|---|---|---|---|---|---|---|
| 1 | **Total Students** | Total unique enrolled students | `COUNT(DISTINCT student_id)` | Student | Includes `Present`, `Fail`, and `Absent` students | `120` |
| 2 | **Average Marks (%)** | Mean valid subject score percentage across attempted exams | `ROUND(AVG(marks_obtained / maximum_marks * 100), 2)` | Subject-Exam | Excludes `Absent` (`NULL`) and `*_QUARANTINED` (`NULL`) marks | `77.20%` |
| 3 | **Student Overall Percentage** | Mean valid percentage for a student across attempted subjects | `ROUND(AVG(subject_percentage), 2)` per `student_id` | Student | Partial absences excluded from denominator; fully absent (`0` valid exams) = `NULL` | Student-level (`STU1001` = `96.00%`) |
| 4 | **Pass Rate (%)** | Share of appeared students achieving Grade `D` or higher (`>= 40%`) | `100 * Passed Students / Appeared Students` | Student | Fully absent (`AB`) students excluded from `Appeared`; `F` (`<40%`) counted as Fail | `95.69%` (`111 / 116`) |
| 5 | **Average Attendance (%)** | Mean attendance percentage across students with valid logs | `ROUND(AVG(attendance_percentage), 2)` at student grain | Student | Uses student grain (not repeated across 5 subject rows); quarantined invalid attendance = `NULL` | `83.06%` |
| 6 | **Low Attendance Count** | Number of students strictly below the `75%` mandatory attendance threshold | `COUNT(DISTINCT student_id)` where `attendance_percentage < 75` | Student | Students with `NULL` (quarantined) attendance flagged separately as `Invalid / Missing` | `19` (`15.83%`) |
| 7 | **Absent Students (Fully Absent)** | Students absent across all enrolled subjects | `COUNT(DISTINCT student_id)` where `student_grade = 'AB'` | Student | Separated from `F` so absenteeism does not artificially deflate score averages | `4` (`8` students with >=1 absence) |
| 8 | **Class Topper** | Student(s) with highest `student_overall_percentage` | `DENSE_RANK() OVER (ORDER BY overall_percentage DESC) = 1` | Student | Co-toppers (ties at Rank 1) are all surfaced via `DENSE_RANK() = 1` | `STU1001` (`Sai Saxena`, `96.00%`) |
| 9 | **Student Rank (Tie Handling)** | Competition rank and dense rank for academic standings | `RANK()` (skips after ties: `1,2,3,3,5`) and `DENSE_RANK()` (no gaps: `1,2,3,3,4`) | Student | Both ranks stored so ties are transparent (`94.0%`, `91.0%`, `82.0%`, etc.) | Topper Rank `1` |
| 10 | **Final Grade (`CALCULATE_STUDENT_GRADE`)** | Academic letter grade assigned from `GRADE_POLICY` | `A+` (`90–100`), `A` (`80–89.99`), `B` (`70–79.99`), `C` (`60–69.99`), `D` (`40–59.99`), `F` (`<40`), `AB` (`Absent`) | Student | Invalid marks (`<0` or `>100`) raise `ORA-20003`; missing ID raises `ORA-20001` | `A+:16, A:48, B:26, C:14, D:7, F:5, AB:4` |
