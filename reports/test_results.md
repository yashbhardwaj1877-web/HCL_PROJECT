# Verification and Test Results Report

## 1. Environment & Scope Transparency

| Component | Verification Method | Status | Notes |
|---|---|---|---|
| Python Data Generation (`data_generation.py`) | Executed directly on Python 3.14.7 | **PASS** | Generated `students_marks.csv` (605×8) and `attendance.csv` (124×4) |
| Python Cleaning Pipeline (`data_cleaning.py`) | Executed directly on Python 3.14.7 | **PASS** | Generated `cleaned_student_data.csv` (600×20), `quarantined_records.csv` (34 rows), and `data_quality_report.md` |
| Jupyter Analysis Notebook (`student_analysis.ipynb`) | Executed all 10 code cells in-process via IPython + Matplotlib | **PASS** | All tables and 4 EDA visualizations rendered cleanly with zero exceptions |
| SQL Analytics Parity (Queries 1–12) | Executed matching schema & queries in SQLite and cross-checked with Python | **PASS** | 100% numeric parity across all KPIs, groupings, and rankings |
| Manual 20-Student Grade Verification | Manual arithmetic check vs simulated `CALCULATE_STUDENT_GRADE` vs dataset | **PASS** | 20 / 20 students matched exactly |
| Live Oracle DB (`sqlplus`) Execution | Not available in local environment | **NOT RUN** | `sqlplus` / Oracle Server is not installed locally; DDL/DML/PLSQL scripts are syntax-reviewed for Oracle 12c+ |
| Power BI Desktop `.pbix` GUI Build | Not available in local environment | **NOT RUN** | Power BI Desktop is not installed locally; full DAX, data model, and build guide provided |

## 2. Cross-Platform Totals Comparison (Python vs SQL vs DAX Formula Parity)

| KPI Metric | Python (Pandas) | SQLite (Oracle-Mirror SQL) | Power BI DAX Formula Logic | Match Status |
|---|---:|---:|---|---|
| Total Enrolled Students | 120 | 120 | `DISTINCTCOUNT(student_id)` -> 120 | **PASS** |
| Average Subject Marks (%) | 77.2% | 77.2% | `ROUND(AVERAGE(subject_percentage), 2)` -> 77.2% | **PASS** |
| Average Attendance (%) | 83.06% | 83.06% | Student-grain `AVERAGEX(VALUES(student_id), ...)` -> 83.06% | **PASS** |
| Appeared Students | 116 | 116 | `student_grade <> "AB"` -> 116 | **PASS** |
| Passed Students | 111 | 111 | `student_pass_status = "Pass"` -> 111 | **PASS** |
| Pass Rate (Appeared %) | 95.69% | 95.69% | `DIVIDE([Passed Students], [Appeared Students])` -> 95.69% | **PASS** |
| Fully Absent Students (AB) | 4 | 4 | `student_grade = "AB"` -> 4 | **PASS** |
| Low Attendance Students (<75%) | 19 | 19 | `attendance_status = "Low Attendance (<75%)"` -> 19 | **PASS** |
| Class Topper | STU1001 (Sai Saxena, 96.0%) | STU1001 (Sai Saxena, 96.0%) | `Topper` measure (`MAXX`) | **PASS** |

## 3. Manual Verification of 20 Sample Students

Full row-by-row breakdown saved in [`reports/manual_verification_20_students.csv`](manual_verification_20_students.csv).

| Student ID | Name | Dept | Sem | Valid Subj | Manual % | Manual Grade | PL/SQL Grade | Dataset Grade | Status |
|---|---|---|---:|---:|---:|---|---|---|---|
| `STU1001` | Sai Saxena | CSE | 3 | 5 | 96.0 | `A+` | `A+` | `A+` | **PASS** |
| `STU1031` | Sakshi Bansal | ECE | 3 | 5 | 94.0 | `A+` | `A+` | `A+` | **PASS** |
| `STU1061` | Aditi Tiwari | IT | 3 | 5 | 94.0 | `A+` | `A+` | `A+` | **PASS** |
| `STU1016` | Anika Mehta | CSE | 4 | 5 | 91.0 | `A+` | `A+` | `A+` | **PASS** |
| `STU1091` | Riya Pandey | MECH | 3 | 5 | 91.0 | `A+` | `A+` | `A+` | **PASS** |
| `STU1005` | Pranav Gupta | CSE | 3 | 5 | 82.0 | `A` | `A` | `A` | **PASS** |
| `STU1065` | Kavya Malhotra | IT | 3 | 5 | 82.0 | `A` | `A` | `A` | **PASS** |
| `STU1014` | Kiara Bhat | CSE | 3 | 4 | 77.5 | `B` | `B` | `B` | **PASS** |
| `STU1044` | Sai Nair | ECE | 3 | 4 | 80.25 | `A` | `A` | `A` | **PASS** |
| `STU1028` | Riya Verma | CSE | 4 | 0 | N/A | `AB` | `AB` | `AB` | **PASS** |
| `STU1059` | Karthik Patel | ECE | 4 | 0 | N/A | `AB` | `AB` | `AB` | **PASS** |
| `STU1018` | Simran Verma | CSE | 4 | 4 | 93.5 | `A+` | `A+` | `A+` | **PASS** |
| `STU1078` | Sneha Saxena | IT | 4 | 4 | 89.5 | `A` | `A` | `A` | **PASS** |
| `STU1011` | Sneha Agarwal | CSE | 3 | 5 | 60.6 | `C` | `C` | `C` | **PASS** |
| `STU1041` | Bhavna Pandey | ECE | 3 | 5 | 59.2 | `D` | `D` | `D` | **PASS** |
| `STU1021` | Ishaan Bansal | CSE | 4 | 5 | 34.8 | `F` | `F` | `F` | **PASS** |
| `STU1051` | Mayank Kumar | ECE | 4 | 5 | 31.0 | `F` | `F` | `F` | **PASS** |
| `STU1076` | Pari Yadav | IT | 4 | 5 | 37.0 | `F` | `F` | `F` | **PASS** |
| `STU1101` | Gaurav Bose | MECH | 3 | 5 | 30.0 | `F` | `F` | `F` | **PASS** |
| `STU1116` | Aditi Mishra | MECH | 4 | 5 | 38.2 | `F` | `F` | `F` | **PASS** |

## 4. PL/SQL Exception & Edge-Case Logic Verification

| Test Case | Expected Behavior | Observed Result | Status |
|---|---|---|---|
| Fully Absent Student (`STU1028`) | Assigned `AB` (not `F`) with `overall_percentage = NULL` | Returned `AB` | **PASS** |
| Partially Absent Student (`STU1014`) | Average computed over 4 valid Present exams; 1 Absent exam excluded | Computed `77.5%` -> `B` | **PASS** |
| Invalid > 100 | Reject via custom exception (`-20001` / `-20003`) | `PASS (ORA-20003: Invalid marks percentage 112.0)` | **PASS** |
| Invalid < 0 | Reject via custom exception (`-20001` / `-20003`) | `PASS (ORA-20003: Invalid marks percentage -10.0)` | **PASS** |
| Non-existent student | Reject via custom exception (`-20001` / `-20003`) | `PASS (ORA-20001: Student ID STU9999 not found)` | **PASS** |

## 5. Tie Ranking Verification (`RANK()` vs `DENSE_RANK()`)

| Student ID | Name | Overall % | `RANK()` (Standard) | `DENSE_RANK()` (Dense) |
|---|---|---:|---:|---:|
| `STU1031` | Sakshi Bansal | 94.0% | 3 | 3 |
| `STU1061` | Aditi Tiwari | 94.0% | 3 | 3 |
| `STU1016` | Anika Mehta | 91.0% | 12 | 11 |
| `STU1047` | Priya Agarwal | 91.0% | 12 | 11 |
| `STU1091` | Riya Pandey | 91.0% | 12 | 11 |
| `STU1105` | Tushar Reddy | 91.0% | 12 | 11 |
| `STU1037` | Anika Patel | 89.6% | 17 | 13 |
| `STU1079` | Garima Yadav | 89.6% | 17 | 13 |
| `STU1038` | Nikhil Tiwari | 89.0% | 21 | 16 |
| `STU1084` | Reyansh Gupta | 89.0% | 21 | 16 |
| `STU1049` | Karthik Kulkarni | 88.8% | 23 | 17 |
| `STU1050` | Nandini Singh | 88.8% | 23 | 17 |
| `STU1095` | Shruti Iyer | 87.6% | 27 | 20 |
| `STU1109` | Rahul Mehta | 87.6% | 27 | 20 |
| `STU1072` | Aditya Joshi | 87.4% | 29 | 21 |
| `STU1099` | Diya Sinha | 87.4% | 29 | 21 |
| `STU1006` | Pooja Bose | 86.8% | 31 | 22 |
| `STU1008` | Varun Saxena | 86.8% | 31 | 22 |
| `STU1022` | Rahul Iyer | 86.8% | 31 | 22 |
| `STU1034` | Muskan Agarwal | 86.2% | 35 | 24 |
| `STU1062` | Swati Malhotra | 86.2% | 35 | 24 |
| `STU1007` | Tushar Bansal | 84.0% | 42 | 30 |
| `STU1080` | Kiara Mishra | 84.0% | 42 | 30 |
| `STU1005` | Pranav Gupta | 82.0% | 49 | 36 |
| `STU1019` | Swati Bhat | 82.0% | 49 | 36 |
| `STU1032` | Diya Bose | 82.0% | 49 | 36 |
| `STU1057` | Sneha Kapoor | 82.0% | 49 | 36 |
| `STU1063` | Arjun Bansal | 82.0% | 49 | 36 |
| `STU1065` | Kavya Malhotra | 82.0% | 49 | 36 |
| `STU1004` | Sai Kulkarni | 80.4% | 58 | 40 |
| `STU1092` | Ishaan Agarwal | 80.4% | 58 | 40 |
| `STU1102` | Siddharth Saxena | 80.4% | 58 | 40 |
| `STU1085` | Deepak Deshmukh | 80.2% | 62 | 42 |
| `STU1089` | Bhavna Singh | 80.2% | 62 | 42 |
| `STU1117` | Dev Chauhan | 80.2% | 62 | 42 |
| `STU1052` | Akash Sharma | 78.2% | 67 | 45 |
| `STU1075` | Sakshi Reddy | 78.2% | 67 | 45 |
| `STU1071` | Garima Jain | 77.0% | 71 | 48 |
| `STU1083` | Ananya Sharma | 77.0% | 71 | 48 |
| `STU1120` | Meera Gupta | 77.0% | 71 | 48 |
| `STU1090` | Riya Kulkarni | 76.8% | 74 | 49 |
| `STU1107` | Pari Sinha | 76.8% | 74 | 49 |
| `STU1009` | Sneha Patel | 75.4% | 79 | 53 |
| `STU1043` | Meera Deshmukh | 75.4% | 79 | 53 |
| `STU1012` | Shaurya Sinha | 75.0% | 81 | 54 |
| `STU1053` | Abhishek Saxena | 75.0% | 81 | 54 |
| `STU1026` | Gaurav Kumar | 72.6% | 87 | 59 |
| `STU1027` | Diya Tiwari | 72.6% | 87 | 59 |
| `STU1086` | Nikhil Pandey | 65.6% | 92 | 63 |
| `STU1114` | Vivaan Bansal | 65.6% | 92 | 63 |
| `STU1010` | Priya Pandey | 64.0% | 96 | 66 |
| `STU1048` | Simran Reddy | 64.0% | 96 | 66 |
| `STU1082` | Kunal Kumar | 60.8% | 101 | 70 |
| `STU1106` | Arjun Gupta | 60.8% | 101 | 70 |
