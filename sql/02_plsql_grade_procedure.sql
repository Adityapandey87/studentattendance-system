-- ============================================================================
-- Project 12: PL/SQL Grade & Attendance Calculation Procedure
-- File: 02_plsql_grade_procedure.sql
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_compute_student_grades AS
BEGIN
    -- Step 1: Compute attendance percentage & total marks (Absent -> 0 external)
    UPDATE fact_student_performance
    SET
        subject_attendance_pct = ROUND((classes_attended / NULLIF(total_classes, 0)) * 100, 2),
        total_marks = CASE
            WHEN UPPER(exam_status) = 'ABSENT' THEN NVL(internal_marks, 0)
            ELSE NVL(internal_marks, 0) + NVL(external_marks, 0)
        END;

    -- Step 2: Assign Grades and Grade Points
    UPDATE fact_student_performance
    SET
        subject_grade = CASE
            WHEN UPPER(exam_status) = 'ABSENT' OR total_marks < 40 THEN 'F'
            WHEN total_marks >= 90 THEN 'O'
            WHEN total_marks >= 80 THEN 'A+'
            WHEN total_marks >= 70 THEN 'A'
            WHEN total_marks >= 60 THEN 'B+'
            WHEN total_marks >= 50 THEN 'B'
            WHEN total_marks >= 45 THEN 'C'
            ELSE 'P'
        END,
        grade_points = CASE
            WHEN UPPER(exam_status) = 'ABSENT' OR total_marks < 40 THEN 0
            WHEN total_marks >= 90 THEN 10
            WHEN total_marks >= 80 THEN 9
            WHEN total_marks >= 70 THEN 8
            WHEN total_marks >= 60 THEN 7
            WHEN total_marks >= 50 THEN 6
            WHEN total_marks >= 45 THEN 5
            ELSE 4
        END;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Grades and attendance percentages updated successfully.');
END sp_compute_student_grades;
/

-- Execute the procedure
BEGIN
    sp_compute_student_grades;
END;
/
