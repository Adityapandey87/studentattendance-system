-- ============================================================================
-- Project 12: Analytical Views & Reporting Queries
-- File: 03_views_and_queries.sql
-- ============================================================================

-- View 1: Consolidated Student Performance, SGPA, Low-Attendance Flag & Dense Rank
CREATE OR REPLACE VIEW vw_student_overall_summary AS
WITH student_agg AS (
    SELECT
        s.student_id,
        s.student_name,
        s.department,
        s.section,
        s.semester,
        s.gender,
        s.mentor_name,
        SUM(f.total_classes) AS total_classes_held,
        SUM(f.classes_attended) AS total_classes_attended,
        ROUND((SUM(f.classes_attended) / NULLIF(SUM(f.total_classes), 0)) * 100, 2) AS overall_attendance_pct,
        SUM(f.total_marks) AS total_marks_obtained,
        SUM(sub.max_total) AS total_max_marks,
        ROUND((SUM(f.total_marks) / NULLIF(SUM(sub.max_total), 0)) * 100, 2) AS overall_percentage,
        ROUND(SUM(f.grade_points * sub.credits) / NULLIF(SUM(sub.credits), 0), 2) AS sgpa,
        SUM(CASE WHEN f.subject_grade = 'F' THEN 1 ELSE 0 END) AS backlogs,
        SUM(CASE WHEN UPPER(f.exam_status) = 'ABSENT' THEN 1 ELSE 0 END) AS absent_exams
    FROM dim_students s
    JOIN fact_student_performance f ON s.student_id = f.student_id
    JOIN dim_subjects sub ON f.subject_code = sub.subject_code
    GROUP BY s.student_id, s.student_name, s.department, s.section, s.semester, s.gender, s.mentor_name
)
SELECT
    sa.*,
    CASE
        WHEN sa.overall_attendance_pct < 75.0 THEN 'Below Threshold (<75%)'
        ELSE 'Eligible (>=75%)'
    END AS attendance_flag,
    CASE
        WHEN sa.backlogs = 0 THEN 'Pass'
        ELSE 'Fail'
    END AS result_status,
    DENSE_RANK() OVER (ORDER BY sa.overall_percentage DESC) AS overall_rank
FROM student_agg sa;

-- Query 1: Low-Attendance Defaulter List (<75%)
SELECT student_id, student_name, department, section, overall_attendance_pct, overall_percentage, result_status, mentor_name
FROM vw_student_overall_summary
WHERE overall_attendance_pct < 75.0
ORDER BY overall_attendance_pct ASC;

-- Query 2: Department-Wise Pass Rate & Toppers
SELECT
    department,
    COUNT(*) AS total_students,
    SUM(CASE WHEN result_status = 'Pass' THEN 1 ELSE 0 END) AS passed_students,
    ROUND(AVG(CASE WHEN result_status = 'Pass' THEN 100.0 ELSE 0.0 END), 2) AS pass_rate_pct,
    ROUND(AVG(overall_percentage), 2) AS avg_percentage,
    ROUND(AVG(overall_attendance_pct), 2) AS avg_attendance_pct
FROM vw_student_overall_summary
GROUP BY department
ORDER BY pass_rate_pct DESC;

-- Query 3: Top 10 Ranked Students (Handling Ties via DENSE_RANK)
SELECT overall_rank, student_id, student_name, department, section, total_marks_obtained, overall_percentage, sgpa
FROM vw_student_overall_summary
WHERE overall_rank <= 10
ORDER BY overall_rank ASC, student_id ASC;
