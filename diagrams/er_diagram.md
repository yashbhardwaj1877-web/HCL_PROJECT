# Entity-Relationship (ER) Diagram & Data Pipeline Architecture

## 1. Oracle Database ER Diagram

```mermaid
erDiagram
    STUDENTS ||--o{ MARKS : "takes (1:N)"
    STUDENTS ||--|| ATTENDANCE : "has (1:1)"
    GRADE_POLICY ||--o{ STUDENTS : "classifies (1:N)"

    STUDENTS {
        VARCHAR2_15 student_id PK "Unique Student ID (e.g., STU1001)"
        VARCHAR2_100 student_name "NOT NULL"
        VARCHAR2_20 department "NOT NULL, CHECK (CSE, ECE, IT, MECH)"
        NUMBER_2 semester "NOT NULL, CHECK (1..8)"
        NUMBER_5_2 overall_percentage "CHECK (0..100 or NULL)"
        VARCHAR2_4 final_grade "CHECK (A+, A, B, C, D, F, AB)"
        VARCHAR2_10 pass_status "CHECK (Pass, Fail, Absent)"
        TIMESTAMP created_at "DEFAULT SYSTIMESTAMP"
    }

    MARKS {
        NUMBER mark_id PK "Identity Surrogate Key"
        VARCHAR2_15 student_id FK "NOT NULL -> STUDENTS.student_id"
        VARCHAR2_100 subject "NOT NULL, UNIQUE(student_id, subject)"
        NUMBER_6_2 marks_obtained "NULL if Absent/Quarantined; CHECK (0..maximum_marks)"
        NUMBER_6_2 maximum_marks "DEFAULT 100, CHECK (>0)"
        VARCHAR2_10 exam_status "NOT NULL, CHECK (Present, Absent)"
        VARCHAR2_35 marks_quality_flag "VALID, ABSENT, *_QUARANTINED"
    }

    ATTENDANCE {
        NUMBER attendance_id PK "Identity Surrogate Key"
        VARCHAR2_15 student_id FK "NOT NULL, UNIQUE -> STUDENTS.student_id"
        NUMBER_4 total_classes "NOT NULL, CHECK (>0)"
        NUMBER_4 attended_classes "CHECK (0..total_classes or NULL)"
        NUMBER_5_2 attendance_percentage "CHECK (0..100 or NULL)"
        VARCHAR2_30 attendance_status "Eligible (>=75%), Low Attendance (<75%), Invalid / Missing"
        VARCHAR2_35 attendance_quality_flag "VALID, RECALCULATED, IMPUTED, *_QUARANTINED"
    }

    GRADE_POLICY {
        VARCHAR2_4 grade_code PK "A+, A, B, C, D, F"
        NUMBER_5_2 min_percentage "NOT NULL"
        NUMBER_5_2 max_percentage "NOT NULL"
        CHAR_1 pass_flag "Y or N"
        VARCHAR2_60 description "Grade Band Description"
    }
```

## 2. End-to-End Analytics Pipeline

```mermaid
flowchart LR
    A["data_generation.py<br/>(Synthetic Seed=42)"] --> B["students_marks.csv (605 rows)<br/>attendance.csv (124 rows)"]
    B --> C["data_cleaning.py &<br/>student_analysis.ipynb"]
    C --> D["cleaned_student_data.csv (600 rows)<br/>quarantined_records.csv (34 events)"]
    D --> E["Oracle SQL Schema<br/>STUDENTS, MARKS, ATTENDANCE, GRADE_POLICY"]
    E --> F["PL/SQL Procedure<br/>CALCULATE_STUDENT_GRADE"]
    E --> G["SQL Views & Analytics<br/>12 Business Queries"]
    D --> H["Power BI Desktop<br/>4-Page Interactive Dashboard"]
    F --> H
```

## 3. Power BI Star-Schema Model

```mermaid
erDiagram
    DIM_STUDENTS ||--o{ FACT_MARKS : "1:N (student_id)"
    DIM_STUDENTS ||--|| FACT_ATTENDANCE : "1:1 (student_id)"

    DIM_STUDENTS {
        string student_id PK
        string student_name
        string department
        int semester
        float student_overall_percentage
        string student_grade
        string student_pass_status
        int student_rank
        int student_dense_rank
    }

    FACT_MARKS {
        string student_id FK
        string subject
        float marks_obtained
        int maximum_marks
        float subject_percentage
        string exam_status
        string marks_quality_flag
    }

    FACT_ATTENDANCE {
        string student_id FK
        int total_classes
        int attended_classes
        float attendance_percentage
        string attendance_status
        string attendance_quality_flag
    }
```
