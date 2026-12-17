-- ============================================================================
-- File:        03_analytics_queries.sql
-- Project:     Student Performance and Attendance Dashboard
-- Description: Complete suite of Oracle SQL analytics queries covering JOINs,
--              GROUP BY, aggregations, window ranking functions, and all 12
--              required academic performance and attendance analyses.
--
-- Tie-Handling Policy:
--   * Standard competition ranking (RANK()) assigns identical rank to tied
--     scores and skips subsequent ranks (e.g., 1, 2, 2, 4).
--   * Dense ranking (DENSE_RANK()) assigns identical rank to tied scores
--     without gaps (e.g., 1, 2, 2, 3).
--   * Top-10 and tie queries explicitly return both RANK() and DENSE_RANK().
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 1: Total Number of Students
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                AS total_students,
    COUNT(DISTINCT department)                              AS total_departments,
    SUM(CASE WHEN pass_status = 'Pass' THEN 1 ELSE 0 END)   AS passed_students,
    SUM(CASE WHEN pass_status = 'Fail' THEN 1 ELSE 0 END)   AS failed_students,
    SUM(CASE WHEN pass_status = 'Absent' THEN 1 ELSE 0 END) AS fully_absent_students
FROM STUDENTS;

-- ----------------------------------------------------------------------------
-- Query 2: Average Marks by Subject (JOIN + GROUP BY + Aggregates)
-- ----------------------------------------------------------------------------
SELECT
    s.department,
    s.semester,
    m.subject,
    COUNT(*)                                                  AS enrolled_students,
    COUNT(m.marks_obtained)                                   AS appeared_valid_count,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) AS absent_count,
    ROUND(AVG(m.marks_obtained), 2)                           AS avg_marks,
    MIN(m.marks_obtained)                                     AS min_marks,
    MAX(m.marks_obtained)                                     AS max_marks
FROM MARKS m
JOIN STUDENTS s ON m.student_id = s.student_id
GROUP BY s.department, s.semester, m.subject
ORDER BY avg_marks DESC;

-- ----------------------------------------------------------------------------
-- Query 3: Student-Wise Academic Percentage (JOIN across all 3 tables)
-- ----------------------------------------------------------------------------
SELECT
    s.student_id,
    s.student_name,
    s.department,
    s.semester,
    COUNT(m.marks_obtained)                                                   AS valid_subjects,
    ROUND(SUM(m.marks_obtained), 2)                                           AS total_marks,
    ROUND(AVG(CASE WHEN m.marks_obtained IS NOT NULL THEN (m.marks_obtained / m.maximum_marks) * 100 END), 2) AS academic_percentage,
    s.final_grade,
    a.attendance_percentage
FROM STUDENTS s
JOIN MARKS m      ON s.student_id = m.student_id
LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
GROUP BY s.student_id, s.student_name, s.department, s.semester, s.final_grade, a.attendance_percentage
ORDER BY academic_percentage DESC NULLS LAST, s.student_id;

-- ----------------------------------------------------------------------------
-- Query 4: Top 10 Students (Using DENSE_RANK / RANK to handle ties cleanly)
-- ----------------------------------------------------------------------------
WITH ranked_students AS (
    SELECT
        s.student_id,
        s.student_name,
        s.department,
        s.semester,
        s.overall_percentage,
        s.final_grade,
        a.attendance_percentage,
        RANK() OVER (ORDER BY s.overall_percentage DESC)       AS std_rank,
        DENSE_RANK() OVER (ORDER BY s.overall_percentage DESC) AS dense_rank
    FROM STUDENTS s
    LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
    WHERE s.overall_percentage IS NOT NULL
)
SELECT *
FROM ranked_students
WHERE std_rank <= 10
ORDER BY std_rank, student_id;

-- ----------------------------------------------------------------------------
-- Query 5: Class Topper (Includes any co-toppers if tied at Rank 1)
-- ----------------------------------------------------------------------------
WITH topper_cte AS (
    SELECT
        s.student_id,
        s.student_name,
        s.department,
        s.semester,
        s.overall_percentage,
        s.final_grade,
        a.attendance_percentage,
        DENSE_RANK() OVER (ORDER BY s.overall_percentage DESC) AS rnk
    FROM STUDENTS s
    LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
    WHERE s.overall_percentage IS NOT NULL
)
SELECT
    student_id,
    student_name,
    department,
    semester,
    overall_percentage,
    final_grade,
    attendance_percentage
FROM topper_cte
WHERE rnk = 1;

-- ----------------------------------------------------------------------------
-- Query 6: Grade Distribution
-- ----------------------------------------------------------------------------
SELECT
    final_grade,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_students
FROM STUDENTS
GROUP BY final_grade
ORDER BY CASE final_grade
    WHEN 'A+' THEN 1
    WHEN 'A'  THEN 2
    WHEN 'B'  THEN 3
    WHEN 'C'  THEN 4
    WHEN 'D'  THEN 5
    WHEN 'F'  THEN 6
    WHEN 'AB' THEN 7
    ELSE 8
END;

-- ----------------------------------------------------------------------------
-- Query 7: Pass Percentage (Appeared vs Total Enrolled)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                AS total_enrolled,
    SUM(CASE WHEN final_grade <> 'AB' THEN 1 ELSE 0 END)    AS appeared_students,
    SUM(CASE WHEN pass_status = 'Pass' THEN 1 ELSE 0 END)   AS passed_students,
    SUM(CASE WHEN pass_status = 'Fail' THEN 1 ELSE 0 END)   AS failed_students,
    SUM(CASE WHEN pass_status = 'Absent' THEN 1 ELSE 0 END) AS fully_absent_students,
    ROUND(
        100.0 * SUM(CASE WHEN pass_status = 'Pass' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN final_grade <> 'AB' THEN 1 ELSE 0 END), 0),
        2
    ) AS pass_rate_appeared_pct,
    ROUND(
        100.0 * SUM(CASE WHEN pass_status = 'Pass' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS pass_rate_enrolled_pct
FROM STUDENTS;

-- ----------------------------------------------------------------------------
-- Query 8: Low Attendance Students (Below 75% Threshold)
-- ----------------------------------------------------------------------------
SELECT
    s.student_id,
    s.student_name,
    s.department,
    s.semester,
    a.attended_classes,
    a.total_classes,
    a.attendance_percentage,
    s.overall_percentage,
    s.final_grade
FROM STUDENTS s
JOIN ATTENDANCE a ON s.student_id = a.student_id
WHERE a.attendance_percentage < 75.00
ORDER BY a.attendance_percentage ASC, s.student_id;

-- ----------------------------------------------------------------------------
-- Query 9: Department-Wise Performance
-- ----------------------------------------------------------------------------
SELECT
    s.department,
    COUNT(DISTINCT s.student_id)                                   AS total_students,
    ROUND(AVG(s.overall_percentage), 2)                            AS avg_overall_percentage,
    ROUND(AVG(a.attendance_percentage), 2)                         AS avg_attendance_percentage,
    SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)        AS passed_students,
    SUM(CASE WHEN a.attendance_percentage < 75 THEN 1 ELSE 0 END)  AS low_attendance_count,
    ROUND(
        100.0 * SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN s.final_grade <> 'AB' THEN 1 ELSE 0 END), 0),
        2
    ) AS pass_rate_appeared_pct
FROM STUDENTS s
LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
GROUP BY s.department
ORDER BY avg_overall_percentage DESC;

-- ----------------------------------------------------------------------------
-- Query 10: Semester-Wise Performance
-- ----------------------------------------------------------------------------
SELECT
    s.semester,
    COUNT(DISTINCT s.student_id)                                   AS total_students,
    ROUND(AVG(s.overall_percentage), 2)                            AS avg_overall_percentage,
    ROUND(AVG(a.attendance_percentage), 2)                         AS avg_attendance_percentage,
    SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)        AS passed_students,
    SUM(CASE WHEN a.attendance_percentage < 75 THEN 1 ELSE 0 END)  AS low_attendance_count,
    ROUND(
        100.0 * SUM(CASE WHEN s.pass_status = 'Pass' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN s.final_grade <> 'AB' THEN 1 ELSE 0 END), 0),
        2
    ) AS pass_rate_appeared_pct
FROM STUDENTS s
LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
GROUP BY s.semester
ORDER BY s.semester;

-- ----------------------------------------------------------------------------
-- Query 11: Students with Identical Marks and Rank (Tie Analysis)
-- ----------------------------------------------------------------------------
WITH ranked AS (
    SELECT
        student_id,
        student_name,
        department,
        semester,
        overall_percentage,
        final_grade,
        RANK() OVER (ORDER BY overall_percentage DESC)       AS standard_rank,
        DENSE_RANK() OVER (ORDER BY overall_percentage DESC) AS dense_rank,
        COUNT(*) OVER (PARTITION BY overall_percentage)      AS students_with_same_score
    FROM STUDENTS
    WHERE overall_percentage IS NOT NULL
)
SELECT
    student_id,
    student_name,
    department,
    semester,
    overall_percentage,
    final_grade,
    standard_rank,
    dense_rank,
    students_with_same_score
FROM ranked
WHERE students_with_same_score > 1
ORDER BY overall_percentage DESC, student_id;

-- ----------------------------------------------------------------------------
-- Query 12: Absent Student Analysis
-- ----------------------------------------------------------------------------
-- 12A. Student-level absence breakdown (Fully Absent vs Partially Absent)
SELECT
    s.student_id,
    s.student_name,
    s.department,
    s.semester,
    COUNT(*)                                                  AS total_subjects,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) AS absent_subject_count,
    CASE
        WHEN SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) = COUNT(*) THEN 'Fully Absent'
        ELSE 'Partially Absent'
    END AS absence_type,
    s.final_grade,
    a.attendance_percentage
FROM STUDENTS s
JOIN MARKS m           ON s.student_id = m.student_id
LEFT JOIN ATTENDANCE a ON s.student_id = a.student_id
GROUP BY s.student_id, s.student_name, s.department, s.semester, s.final_grade, a.attendance_percentage
HAVING SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) > 0
ORDER BY absent_subject_count DESC, s.student_id;

-- 12B. Department-level summary of absences
SELECT
    s.department,
    COUNT(DISTINCT CASE WHEN s.final_grade = 'AB' THEN s.student_id END) AS fully_absent_students,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END)            AS total_absent_exam_slots
FROM STUDENTS s
JOIN MARKS m ON s.student_id = m.student_id
GROUP BY s.department
ORDER BY s.department;
