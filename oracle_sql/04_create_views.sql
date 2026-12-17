-- ============================================================================
-- File:        04_create_views.sql
-- Project:     Student Performance and Attendance Dashboard
-- Description: Analytical views for student performance, low attendance,
--              subject performance, and absent student tracking.
-- ============================================================================

-- 1. Comprehensive Student Performance View
CREATE OR REPLACE VIEW VW_STUDENT_PERFORMANCE AS
WITH student_marks_agg AS (
    SELECT
        m.student_id,
        COUNT(*)                                                  AS total_subjects,
        COUNT(m.marks_obtained)                                   AS valid_present_subjects,
        SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) AS absent_subjects,
        ROUND(SUM(m.marks_obtained), 2)                           AS total_marks_obtained,
        ROUND(SUM(CASE WHEN m.marks_obtained IS NOT NULL THEN m.maximum_marks ELSE 0 END), 2) AS valid_max_marks,
        ROUND(AVG(CASE WHEN m.marks_obtained IS NOT NULL THEN (m.marks_obtained / m.maximum_marks) * 100 END), 2) AS calculated_percentage
    FROM MARKS m
    GROUP BY m.student_id
)
SELECT
    s.student_id,
    s.student_name,
    s.department,
    s.semester,
    sma.total_subjects,
    sma.valid_present_subjects,
    sma.absent_subjects,
    sma.total_marks_obtained,
    sma.valid_max_marks,
    sma.calculated_percentage AS overall_percentage,
    CASE
        WHEN sma.valid_present_subjects = 0 THEN 'AB'
        WHEN sma.calculated_percentage >= 90 THEN 'A+'
        WHEN sma.calculated_percentage >= 80 THEN 'A'
        WHEN sma.calculated_percentage >= 70 THEN 'B'
        WHEN sma.calculated_percentage >= 60 THEN 'C'
        WHEN sma.calculated_percentage >= 40 THEN 'D'
        ELSE 'F'
    END AS calculated_grade,
    CASE
        WHEN sma.valid_present_subjects = 0 THEN 'Absent'
        WHEN sma.calculated_percentage >= 40 THEN 'Pass'
        ELSE 'Fail'
    END AS pass_status,
    a.total_classes,
    a.attended_classes,
    a.attendance_percentage,
    a.attendance_status,
    RANK() OVER (ORDER BY sma.calculated_percentage DESC NULLS LAST)       AS student_rank,
    DENSE_RANK() OVER (ORDER BY sma.calculated_percentage DESC NULLS LAST) AS student_dense_rank
FROM STUDENTS s
JOIN student_marks_agg sma ON s.student_id = sma.student_id
LEFT JOIN ATTENDANCE a     ON s.student_id = a.student_id;

-- 2. Low Attendance Students View (< 75% Attendance Threshold)
CREATE OR REPLACE VIEW VW_LOW_ATTENDANCE_STUDENTS AS
SELECT
    v.student_id,
    v.student_name,
    v.department,
    v.semester,
    v.total_classes,
    v.attended_classes,
    v.attendance_percentage,
    v.attendance_status,
    v.overall_percentage,
    v.calculated_grade AS final_grade,
    v.pass_status
FROM VW_STUDENT_PERFORMANCE v
WHERE v.attendance_percentage < 75.00
ORDER BY v.attendance_percentage ASC, v.student_id;

-- 3. Subject-Wise Performance View
CREATE OR REPLACE VIEW VW_SUBJECT_PERFORMANCE AS
SELECT
    s.department,
    s.semester,
    m.subject,
    COUNT(*)                                                                 AS enrolled_students,
    COUNT(m.marks_obtained)                                                  AS valid_appeared_count,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END)                AS absent_count,
    ROUND(AVG(m.marks_obtained), 2)                                          AS avg_marks,
    MIN(m.marks_obtained)                                                    AS min_marks,
    MAX(m.marks_obtained)                                                    AS max_marks,
    ROUND(
        100.0 * SUM(CASE WHEN m.marks_obtained >= 40 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(m.marks_obtained), 0),
        2
    )                                                                        AS subject_pass_rate_pct
FROM MARKS m
JOIN STUDENTS s ON m.student_id = s.student_id
GROUP BY s.department, s.semester, m.subject;

-- 4. Absent Student Analysis View
CREATE OR REPLACE VIEW VW_ABSENT_STUDENT_ANALYSIS AS
SELECT
    s.student_id,
    s.student_name,
    s.department,
    s.semester,
    COUNT(*)                                                  AS total_subjects,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) AS absent_subjects,
    CASE
        WHEN SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) = COUNT(*) THEN 'Fully Absent'
        ELSE 'Partially Absent'
    END AS absence_category,
    a.attendance_percentage,
    a.attendance_status
FROM STUDENTS s
JOIN MARKS m      ON s.student_id = m.student_id
LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
GROUP BY s.student_id, s.student_name, s.department, s.semester, a.attendance_percentage, a.attendance_status
HAVING SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) > 0;

-- 5. Pass Rate Summary View (Overall & Department-Wise)
CREATE OR REPLACE VIEW VW_PASS_RATE_SUMMARY AS
SELECT
    NVL(s.department, 'ALL') AS department,
    COUNT(*)                                                AS total_enrolled,
    SUM(CASE WHEN s.final_grade <> 'AB' THEN 1 ELSE 0 END)  AS appeared_students,
    SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END) AS passed_students,
    SUM(CASE WHEN s.pass_status = 'Fail' THEN 1 ELSE 0 END) AS failed_students,
    SUM(CASE WHEN s.pass_status = 'Absent' THEN 1 ELSE 0 END) AS absent_students,
    ROUND(
        100.0 * SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN s.final_grade <> 'AB' THEN 1 ELSE 0 END), 0),
        2
    ) AS pass_rate_appeared_pct,
    ROUND(
        100.0 * SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS pass_rate_enrolled_pct
FROM STUDENTS s
GROUP BY ROLLUP(s.department);

-- 6. Class & Department Topper View (Includes Co-Toppers via DENSE_RANK)
CREATE OR REPLACE VIEW VW_CLASS_TOPPER AS
WITH ranked_perf AS (
    SELECT
        v.student_id,
        v.student_name,
        v.department,
        v.semester,
        v.overall_percentage,
        v.calculated_grade AS final_grade,
        v.attendance_percentage,
        DENSE_RANK() OVER (ORDER BY v.overall_percentage DESC)                       AS overall_dense_rank,
        DENSE_RANK() OVER (PARTITION BY v.department ORDER BY v.overall_percentage DESC) AS dept_dense_rank
    FROM VW_STUDENT_PERFORMANCE v
    WHERE v.overall_percentage IS NOT NULL
)
SELECT
    student_id,
    student_name,
    department,
    semester,
    overall_percentage,
    final_grade,
    attendance_percentage,
    overall_dense_rank,
    dept_dense_rank,
    CASE
        WHEN overall_dense_rank = 1 THEN 'Overall Class Topper'
        ELSE 'Department Topper'
    END AS topper_scope
FROM ranked_perf
WHERE overall_dense_rank = 1 OR dept_dense_rank = 1
ORDER BY overall_dense_rank, department, student_id;
