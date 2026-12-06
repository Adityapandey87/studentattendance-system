# Project 12: Student Performance and Attendance Dashboard

Complete end-to-end Data Analytics project built as per the **ABES 2nd Year B.Tech Data Analyst Project Specification (Project No. 12)**.

## Folder Structure
```text
Project_12_Student_Performance_Attendance/
├── data/
│   ├── raw/
│   │   ├── students_master_raw.csv               # Raw student master (includes duplicate test records)
│   │   ├── subjects_master.csv                   # Subject metadata & credits
│   │   ├── student_marks_raw.csv                 # Raw internal/external marks (includes Absent cases)
│   │   └── student_attendance_raw.csv            # Subject-wise classes held & attended
│   └── processed/
│       ├── fact_student_subject_performance.csv  # Cleaned & merged subject-level fact table
│       ├── dim_student_performance_summary.csv   # Student-level KPIs, SGPA, grades & dense rank
│       ├── low_attendance_defaulters.csv         # Defaulter list (<75% attendance)
│       └── hand_check_20_students.csv            # 20-student manual verification audit sample
├── notebooks/
│   └── Project_12_Student_Performance_Attendance.ipynb  # Complete executed Jupyter Notebook
├── sql/
│   ├── 01_schema_ddl.sql                         # Oracle Star-Schema DDL (Tables, Constraints, Indexes)
│   ├── 02_plsql_grade_procedure.sql              # Oracle PL/SQL automated grade & SGPA procedure
│   └── 03_views_and_queries.sql                  # Analytical views, DENSE_RANK toppers & defaulter queries
├── powerbi/
│   └── PowerBI_Dashboard_DAX_Guide.md            # Power BI layout blueprint & DAX measures
├── docs/
│   └── Project_12_Documentation_and_DQ_Report.md # Problem statement, Star Schema, DQ Report & Insights
├── outputs/
│   └── charts/
│       └── executive_dashboard_summary.png       # High-resolution 4-panel analytical summary chart
└── README.md
```

## How to Run
1. **Jupyter Notebook:** Open `notebooks/Project_12_Student_Performance_Attendance.ipynb` in Jupyter Lab / VS Code / Google Colab. All cells are pre-executed with outputs and charts saved.
2. **Oracle SQL & PL/SQL:** Run `sql/01_schema_ddl.sql`, load the CSVs into `dim_students`, `dim_subjects`, and `fact_student_performance`, then run `sql/02_plsql_grade_procedure.sql` and `sql/03_views_and_queries.sql`.
3. **Power BI:** Import the CSV files from `data/processed/` into Power BI Desktop and follow `powerbi/PowerBI_Dashboard_DAX_Guide.md`.
