# Academic Analytics Insights Summary

> **Note:** Derived from synthetic second-year B.Tech dataset (`120` students, `600` subject records, `seed=42`).

## 1. Executive KPIs

- **Total Enrolled Students:** 120 across 4 departments (`CSE`, `ECE`, `IT`, `MECH`) and Semesters 3 & 4.
- **Overall Average Subject Marks:** **77.2%** across all valid attempted exams.
- **Pass Rate (Appeared Students):** **95.69%** (111 passed out of 116 appeared; 4 students were fully absent).
- **Overall Average Attendance:** **83.06%**, with **19 students (15.83%)** falling below the mandatory **75%** threshold.
- **Class Topper:** **Sai Saxena (`STU1001`)** from `CSE` Sem 3 with **96.0%** (Grade `A+`).

## 2. Grade Distribution Breakdown

| Grade | Count | Share (%) |
|---|---:|---:|
| `A+` | 16 | 13.33% |
| `A` | 48 | 40.0% |
| `B` | 26 | 21.67% |
| `C` | 14 | 11.67% |
| `D` | 7 | 5.83% |
| `F` | 5 | 4.17% |
| `AB` | 4 | 3.33% |

## 3. Department-Wise Performance

| Department | Students | Avg Marks (%) | Avg Attendance (%) | Low Attendance (<75%) | Pass Rate (%) |
|---|---:|---:|---:|---:|---:|
| `CSE` | 30 | 80.48% | 84.08% | 3 | 96.55% |
| `MECH` | 30 | 77.21% | 83.75% | 5 | 93.1% |
| `ECE` | 30 | 75.65% | 82.93% | 5 | 96.55% |
| `IT` | 30 | 75.44% | 81.49% | 6 | 96.55% |

## 4. Semester-Wise Performance

| Semester | Students | Avg Marks (%) | Avg Attendance (%) | Low Attendance (<75%) | Pass Rate (%) |
|---:|---:|---:|---:|---:|---:|
| Semester 3 | 60 | 79.38% | 83.97% | 8 | 98.33% |
| Semester 4 | 60 | 74.86% | 82.06% | 11 | 92.86% |

## 5. Key Analytical Findings

1. **Strong Positive Link Between Attendance and Marks:** Pearson correlation between attendance percentage and overall academic percentage is **`r = 0.561`**. Students meeting the `>=75%` attendance requirement averaged **81.23%**, compared to **58.45%** among students below 75% attendance (a **22.78 percentage-point** gap).
2. **Subject Performance Spread:** Highest-scoring subject is **Object Oriented Programming** (`CSE`, avg **84.53%**), whereas **Analog Circuits** (`ECE`, avg **68.0%**) shows the lowest average.
3. **Absenteeism Impact:** 4 students (`STU1028`, `STU1059`, `STU1088`, `STU1119`) missed all 5 exams and were isolated under grade `AB`, while 4 additional students missed 1 exam each. Keeping `AB` separate prevents artificial deflation of subject averages and pass-rate distortion.
4. **Tie-Handling Transparency:** 3 distinct score ties exist (`94.00%` at Rank 2, `91.00%` at Rank 4, and `82.00%`), confirming why `RANK()` and `DENSE_RANK()` are both surfaced in SQL and Power BI.

## 6. Actionable Academic Recommendations

- **Early-Warning Intervention at <75% Attendance:** Trigger automated advisor alerts when a student crosses below 78% mid-semester so they can recover before exam debarment.
- **Targeted Remedial Sessions:** Prioritize tutoring support for lower-scoring subjects like **Analog Circuits**.
- **Separate Academic & Absence Tracking:** Continue reporting `AB` separately from `F` in university transcripts and dashboards for accurate pass-rate governance.
- **Data Entry Validation at Source:** Enforce input range checks (`0–100` for marks, `0–total_classes` for attendance) in ERP forms to eliminate out-of-range anomalies prior to analytics ingestion.
