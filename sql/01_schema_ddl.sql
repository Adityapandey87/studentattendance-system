-- ============================================================================
-- Project 12: Student Performance and Attendance Dashboard
-- File: 01_schema_ddl.sql (Oracle 19c/21c Star-Schema DDL)
-- ============================================================================

-- Drop existing tables if re-running
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE fact_student_performance CASCADE CONSTRAINTS';
    EXECUTE IMMEDIATE 'DROP TABLE dim_students CASCADE CONSTRAINTS';
    EXECUTE IMMEDIATE 'DROP TABLE dim_subjects CASCADE CONSTRAINTS';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

-- Dimension Table: Students
CREATE TABLE dim_students (
    student_id      VARCHAR2(20) PRIMARY KEY,
    student_name    VARCHAR2(100) NOT NULL,
    department      VARCHAR2(20)  NOT NULL,
    section         VARCHAR2(5)   NOT NULL,
    semester        NUMBER(2)     NOT NULL,
    gender          VARCHAR2(15),
    mentor_name     VARCHAR2(100)
);

-- Dimension Table: Subjects
CREATE TABLE dim_subjects (
    subject_code    VARCHAR2(15) PRIMARY KEY,
    subject_name    VARCHAR2(100) NOT NULL,
    credits         NUMBER(2)     NOT NULL,
    max_internal    NUMBER(3)     DEFAULT 30,
    max_external    NUMBER(3)     DEFAULT 70,
    max_total       NUMBER(3)     DEFAULT 100
);

-- Fact Table: Student Subject Performance & Attendance
CREATE TABLE fact_student_performance (
    perf_id                 NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id              VARCHAR2(20) NOT NULL REFERENCES dim_students(student_id),
    subject_code            VARCHAR2(15) NOT NULL REFERENCES dim_subjects(subject_code),
    internal_marks          NUMBER(5,2)  DEFAULT 0,
    external_marks          NUMBER(5,2)  DEFAULT 0,
    total_marks             NUMBER(5,2)  DEFAULT 0,
    exam_status             VARCHAR2(15) DEFAULT 'Present',
    total_classes           NUMBER(4)    NOT NULL,
    classes_attended        NUMBER(4)    NOT NULL,
    subject_attendance_pct  NUMBER(5,2),
    subject_grade           VARCHAR2(5),
    grade_points            NUMBER(2),
    CONSTRAINT uq_student_subject UNIQUE (student_id, subject_code),
    CONSTRAINT chk_att_bounds CHECK (classes_attended <= total_classes)
);

CREATE INDEX idx_fact_student ON fact_student_performance(student_id);
CREATE INDEX idx_fact_subject ON fact_student_performance(subject_code);
