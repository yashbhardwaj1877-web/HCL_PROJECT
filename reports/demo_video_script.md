# Demo Video Recording Script & Walkthrough Guide (3–5 Minutes)

Use this shot-by-shot script when recording your project demo video after building the `.pbix` in Power BI Desktop and running the Oracle SQL scripts.

---

### Segment 1: Introduction & Problem Statement (0:00 – 0:45)
- **Visual:** `README.md` + `diagrams/er_diagram.md`
- **Talking Points:**
  - *Student Performance and Attendance Dashboard* (Education / Academic Analytics).
  - Problem: Disconnected marks & attendance sheets containing duplicates, invalid scores, missing values, and absent students wrongly scored as `0`.
  - Stack: Python (Pandas, NumPy, Matplotlib/Seaborn), Oracle SQL & PL/SQL, Microsoft Power BI, Git/GitHub.

### Segment 2: Python Data Cleaning & Audit Trail (0:45 – 1:45)
- **Visual:** VS Code / Jupyter showing `python/data_cleaning.py`, `python/student_analysis.ipynb`, and `reports/data_quality_report.md`.
- **Talking Points:**
  - Raw inputs: `students_marks.csv` (`605` rows) & `attendance.csv` (`124` rows) across `120` synthetic B.Tech students.
  - Show how duplicates (`5` marks, `4` attendance) are logged before removal, absent students (`24` slots, `4` fully absent) are separated, and out-of-range anomalies (`-12`, `115`, `999`, `64/60`) are quarantined to `datasets/quarantined_records.csv` without silent deletion.
  - Show exported `datasets/cleaned_student_data.csv` (`600` rows) and `reports/low_attendance_students.csv` (`19` students `<75%`).
  - Scroll through the 4 EDA plots in `student_analysis.ipynb` highlighting the `r = 0.561` correlation between attendance and marks.

### Segment 3: Oracle Database Schema, Views & PL/SQL Procedure (1:45 – 3:00)
- **Visual:** Oracle SQL Developer showing `01_create_tables.sql`, `04_create_views.sql`, `03_analytics_queries.sql`, and `05_grade_procedure.sql`.
- **Talking Points:**
  - Show `STUDENTS`, `MARKS`, `ATTENDANCE`, and `GRADE_POLICY` constraints (PK, FK, `CHECK`, `UNIQUE`).
  - Run `VW_LOW_ATTENDANCE_STUDENTS`, `VW_PASS_RATE_SUMMARY`, and `VW_CLASS_TOPPER`.
  - Demonstrate `CALCULATE_STUDENT_GRADE` handling normal scores, absent students (`AB`), and raising custom exceptions (`-20001`, `-20003`) for invalid inputs.
  - Highlight `RANK()` vs `DENSE_RANK()` for tied scores (`94.0%`, `91.0%`, `82.0%`).

### Segment 4: Power BI 4-Page Dashboard Walkthrough (3:00 – 4:15)
- **Visual:** Power BI Desktop `.pbix` report.
- **Talking Points:**
  - **Page 1 (Executive Overview):** KPI cards (`120` Students, `77.2%` Avg Marks, `95.69%` Pass Rate, `83.06%` Avg Attendance, `4` Absent), Grade Distribution.
  - **Page 2 (Academic Performance):** Drill down `Department -> Semester -> Subject`, Top 10 & Class Topper (`STU1001` Sai Saxena, `96.0%`), Rank leaderboard.
  - **Page 3 (Attendance Analysis):** `19` Low-Attendance Students (`<75%`) with conditional formatting, Attendance vs Marks scatter plot with `75%` reference line.
  - **Page 4 (Student Details):** Slicers (`Department`, `Semester`, `Subject`, `Grade`), drill-through from Page 2/3, and custom student tooltips.

### Segment 5: Verification & Conclusion (4:15 – 4:45)
- **Visual:** `reports/manual_verification_20_students.csv` and `reports/test_results.md`.
- **Talking Points:**
  - Show **20 / 20 PASS** hand-checked student grade verification and cross-tool KPI reconciliation across Python, SQL, and DAX.
  - Summarize actionable academic insights (`22.78` percentage-point gap between eligible vs `<75%` attendance students) and close.
