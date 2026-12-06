# Power BI Dashboard Build Guide (.pbix Blueprint)
Load the processed CSVs from `data/processed/` (`dim_student_performance_summary.csv`, `fact_student_subject_performance.csv`, `low_attendance_defaulters.csv`) into Power BI Desktop.

## Recommended 3-Page Layout
1. **Page 1: Executive Class Overview**
   - **KPI Cards:** Total Students (120), Overall Pass Rate %, Average Attendance %, Low-Attendance Defaulters Count (10), Cohort Average SGPA.
   - **Visuals:** Clustered Bar Chart (Department Pass Rate vs Avg Marks), Donut Chart (Grade Distribution), Scatter Chart (Attendance % vs Overall Marks % with 75% Constant Line).
   - **Slicers:** Department, Section, Gender, Attendance Flag.
2. **Page 2: Attendance Defaulters & Risk Intervention**
   - **Table Visual:** Student ID, Name, Department, Section, Mentor Name, Overall Attendance %, Backlogs, Result Status (with conditional red formatting for `<75%`).
3. **Page 3: Toppers Leaderboard & Subject Drill-Down**
   - **Toppers Table:** Filtered by `overall_rank <= 10` sorted ascending.
   - **Subject Matrix:** Subject Name vs Average Internal, Average External, Average Total, and Fail Count.

## Core DAX Measures
```dax
Total Students = DISTINCTCOUNT(dim_student_performance_summary[student_id])

Pass Rate % = 
DIVIDE(
    CALCULATE(COUNTROWS(dim_student_performance_summary), dim_student_performance_summary[result_status] = "Pass"),
    [Total Students],
    0
) * 100

Low Attendance Count = 
CALCULATE(
    COUNTROWS(dim_student_performance_summary),
    dim_student_performance_summary[overall_attendance_pct] < 75
)

Average SGPA = AVERAGE(dim_student_performance_summary[sgpa])
```
