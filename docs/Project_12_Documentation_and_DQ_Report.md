# Project 12: Student Performance and Attendance Dashboard — Technical Documentation & Data Quality Report

## 1. Problem Statement & KPI Definitions
- **Objective:** Integrate student attendance logs and semester examination marks across 120 students (5 core subjects) to automate grade/SGPA computation, flag low-attendance defaulters (<75%), and provide department/class-level executive dashboards.
- **KPIs:**
  1. **Overall Attendance %** = `(Classes Attended / Total Classes) * 100`
  2. **Attendance Eligibility Flag** = `Below Threshold (<75%)` vs `Eligible (>=75%)`
  3. **Overall Percentage** = `(Total Marks Obtained / 500) * 100`
  4. **SGPA** = `SUM(Grade Points * Subject Credits) / SUM(Subject Credits)`
  5. **Cohort Pass Rate %** = `(Students with 0 Backlogs / Total Students) * 100`
  6. **Class Rank** = `DENSE_RANK()` ordered by `overall_percentage DESC`

## 2. Star-Schema Architecture
```
+---------------------+          +-----------------------------------+          +---------------------+
|    dim_students     |          |     fact_student_performance      |          |    dim_subjects     |
+---------------------+          +-----------------------------------+          +---------------------+
| PK student_id       |<---+     | PK perf_id                        |     +--->| PK subject_code     |
|    student_name     |    +-----| FK student_id                     |     |    |    subject_name     |
|    department       |          | FK subject_code                   |-----+    |    credits          |
|    section          |          |    internal_marks                 |          |    max_internal     |
|    semester         |          |    external_marks                 |          |    max_external     |
|    gender           |          |    total_marks                    |          |    max_total        |
|    mentor_name      |          |    exam_status                    |          +---------------------+
+---------------------+          |    total_classes                  |
                                 |    classes_attended               |
                                 |    subject_attendance_pct         |
                                 |    subject_grade                  |
                                 |    grade_points                   |
                                 +-----------------------------------+
```

## 3. Data Quality & Test Case Audit Report
| Test Case / Check | Finding in Raw Data | Resolution Applied | Verification Status |
|---|---|---|---|
| **Duplicate Student IDs** | 2 duplicate rows in `students_master_raw.csv` (`2025B0101005`, `2025B0101020`) | Deduplicated using `drop_duplicates(subset=['student_id'], keep='first')` | PASS (120 unique students) |
| **Absent Exam Marks (`NaN`)** | 2 records (`2025B0101010` in CS202, `2025B0101030` in MA201) had `exam_status='Absent'` & `NaN` external marks | Flagged `is_absent=True`, imputed `external_marks=0`, forced grade `'F'` | PASS |
| **Attendance Below 75%** | 10 students identified below the 75.0% threshold (range: 60.42% to 72.34%) | Flagged as `Below Threshold (<75%)` and exported to `low_attendance_defaulters.csv` | PASS |
| **Tie in Rank** | `2025B0101001` and `2025B0101002` tied at 415/500 (83.0%) | Used `DENSE_RANK()` so both share identical rank without skipping the next rank | PASS |
| **20-Student Hand-Check** | Sampled 20 students across departments | Verified manual marks, SGPA, grade, and rank against Python & SQL outputs | PASS (100% Match) |

## 4. Key Insights Summary
1. **Attendance-Performance Correlation:** Positive correlation ($r = 0.20$) between attendance % and exam score; students below 75% attendance averaged noticeably lower marks and accounted for critical academic risk cases.
2. **Department Performance:** ECE led with a **96.7% pass rate**, followed by CSE (**93.3%**), AIML (**90.0%**), and IT (**90.0%**).
3. **Subject Difficulty:** Database Management Systems (CS202) had the highest average score (**70.0/100**), while Operating Systems (CS203) had the lowest average (**67.7/100**).
