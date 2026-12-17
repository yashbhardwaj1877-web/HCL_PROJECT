-- ============================================================================
-- File:        05_grade_procedure.sql
-- Project:     Student Performance and Attendance Dashboard
-- Description: PL/SQL stored procedure CALCULATE_STUDENT_GRADE and batch
--              recalculation utility with configurable GRADE_POLICY lookup,
--              absent-student separation, invalid-mark validation, and
--              structured exception handling.
--
-- Grading Policy (stored in GRADE_POLICY table for easy updates):
--   90.00 - 100.00 -> A+ (Pass)
--   80.00 -  89.99 -> A  (Pass)
--   70.00 -  79.99 -> B  (Pass)
--   60.00 -  69.99 -> C  (Pass)
--   40.00 -  59.99 -> D  (Pass)
--    0.00 -  39.99 -> F  (Fail)
--   Absent         -> AB (Absent - handled separately)
-- ============================================================================

SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE CALCULATE_STUDENT_GRADE (
    p_student_id       IN  STUDENTS.student_id%TYPE,
    p_marks_percentage IN  NUMBER,
    p_grade            OUT STUDENTS.final_grade%TYPE,
    p_exam_status      IN  VARCHAR2 DEFAULT 'Present'
) IS
    -- Custom business validation exceptions
    e_student_not_found EXCEPTION;
    e_invalid_marks     EXCEPTION;
    e_invalid_status    EXCEPTION;

    v_student_exists    NUMBER := 0;
    v_norm_status       VARCHAR2(20);
    v_pass_flag         GRADE_POLICY.pass_flag%TYPE;
    v_pass_status       STUDENTS.pass_status%TYPE;
    v_rounded_pct       NUMBER(5, 2);
BEGIN
    -- 1. Validate that student_id exists in STUDENTS table
    SELECT COUNT(*)
    INTO   v_student_exists
    FROM   STUDENTS
    WHERE  student_id = p_student_id;

    IF v_student_exists = 0 THEN
        RAISE e_student_not_found;
    END IF;

    -- 2. Normalize and validate exam_status parameter
    v_norm_status := INITCAP(TRIM(NVL(p_exam_status, 'Present')));
    IF v_norm_status NOT IN ('Present', 'Absent') THEN
        RAISE e_invalid_status;
    END IF;

    -- 3. Handle Absent students separately (never treated as 0 / F)
    IF v_norm_status = 'Absent' THEN
        p_grade := 'AB';

        UPDATE STUDENTS
        SET    overall_percentage = NULL,
               final_grade        = 'AB',
               pass_status        = 'Absent'
        WHERE  student_id = p_student_id;

        COMMIT;
        RETURN;
    END IF;

    -- 4. Validate marks percentage for Present students
    IF p_marks_percentage IS NULL OR p_marks_percentage < 0 OR p_marks_percentage > 100 THEN
        RAISE e_invalid_marks;
    END IF;

    v_rounded_pct := ROUND(p_marks_percentage, 2);

    -- 5. Lookup grade dynamically from configurable GRADE_POLICY table
    SELECT grade_code, pass_flag
    INTO   p_grade, v_pass_flag
    FROM   GRADE_POLICY
    WHERE  v_rounded_pct >= min_percentage
    ORDER BY min_percentage DESC
    FETCH FIRST 1 ROW ONLY;

    v_pass_status := CASE WHEN v_pass_flag = 'Y' THEN 'Pass' ELSE 'Fail' END;

    -- 6. Store calculated percentage, grade, and pass status in STUDENTS
    UPDATE STUDENTS
    SET    overall_percentage = v_rounded_pct,
           final_grade        = p_grade,
           pass_status        = v_pass_status
    WHERE  student_id = p_student_id;

    COMMIT;

EXCEPTION
    WHEN e_student_not_found THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20001, 'Student ID "' || p_student_id || '" does not exist in STUDENTS.');

    WHEN e_invalid_status THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20002, 'Invalid exam_status "' || p_exam_status || '". Expected Present or Absent.');

    WHEN e_invalid_marks THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20003, 'Invalid marks percentage (' || NVL(TO_CHAR(p_marks_percentage), 'NULL') || '). Must be between 0 and 100.');

    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20004, 'No matching grade rule found in GRADE_POLICY for percentage ' || TO_CHAR(v_rounded_pct) || '.');

    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in CALCULATE_STUDENT_GRADE: ' || SQLERRM);
END CALCULATE_STUDENT_GRADE;
/

-- ============================================================================
-- Helper Batch Procedure: Recalculate Grades for All Students from MARKS Table
-- ============================================================================
CREATE OR REPLACE PROCEDURE RECALCULATE_ALL_STUDENT_GRADES IS
    v_grade STUDENTS.final_grade%TYPE;
BEGIN
    FOR rec IN (
        SELECT
            s.student_id,
            COUNT(m.marks_obtained) AS valid_present_count,
            ROUND(AVG(CASE WHEN m.marks_obtained IS NOT NULL THEN (m.marks_obtained / m.maximum_marks) * 100 END), 2) AS calc_pct
        FROM STUDENTS s
        LEFT JOIN MARKS m ON s.student_id = m.student_id
        GROUP BY s.student_id
        ORDER BY s.student_id
    ) LOOP
        IF rec.valid_present_count = 0 THEN
            CALCULATE_STUDENT_GRADE(
                p_student_id       => rec.student_id,
                p_marks_percentage => NULL,
                p_grade            => v_grade,
                p_exam_status      => 'Absent'
            );
        ELSE
            CALCULATE_STUDENT_GRADE(
                p_student_id       => rec.student_id,
                p_marks_percentage => rec.calc_pct,
                p_grade            => v_grade,
                p_exam_status      => 'Present'
            );
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Successfully recalculated grades for all students.');
END RECALCULATE_ALL_STUDENT_GRADES;
/

-- ============================================================================
-- Verification & Exception Handling Test Block
-- ============================================================================
DECLARE
    v_grade VARCHAR2(4);
BEGIN
    -- Test 1: Class Topper (96.00% -> A+)
    CALCULATE_STUDENT_GRADE('STU1001', 96.00, v_grade);
    DBMS_OUTPUT.PUT_LINE('Test 1 (STU1001, 96.00%): Grade = ' || v_grade);

    -- Test 2: Boundary check (80.00% -> A)
    CALCULATE_STUDENT_GRADE('STU1005', 82.00, v_grade);
    DBMS_OUTPUT.PUT_LINE('Test 2 (STU1005, 82.00%): Grade = ' || v_grade);

    -- Test 3: Absent student (STU1028 -> AB)
    CALCULATE_STUDENT_GRADE('STU1028', NULL, v_grade, 'Absent');
    DBMS_OUTPUT.PUT_LINE('Test 3 (STU1028, Absent): Grade = ' || v_grade);

    -- Test 4: Invalid marks (> 100) raises -20003
    BEGIN
        CALCULATE_STUDENT_GRADE('STU1001', 112.00, v_grade);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Test 4 (Invalid >100 handled): ' || SQLERRM);
    END;

    -- Test 5: Invalid marks (< 0) raises -20003
    BEGIN
        CALCULATE_STUDENT_GRADE('STU1001', -10.00, v_grade);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Test 5 (Invalid <0 handled): ' || SQLERRM);
    END;

    -- Test 6: Non-existent student_id raises -20001
    BEGIN
        CALCULATE_STUDENT_GRADE('STU9999', 75.00, v_grade);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Test 6 (Missing student handled): ' || SQLERRM);
    END;

    -- Restore exact dataset grades across all 120 students
    RECALCULATE_ALL_STUDENT_GRADES;
END;
/
