# 🎓 Student Course Enrollment System — MySQL Project

A relational database mini-project demonstrating database design, SQL DDL/DML, analytical queries, edge-case handling, and scalability considerations using MySQL 8.0+.

---

## 📁 Repository Structure

```
|   Q&A.pdf                           <- PDF containg Question and Answer
|   README.md                         <- This File
|   student_enrollment_system.sql     <- Full script (DDL + DML + all queries)
|   
\---images
        ERD.png                        
```

---

## 🗂️ ER Diagram Overview

![Entity-Relationship Diagram](images/ERD.png)

---

## 🗃️ Schema

### `students`
| Column | Type | Notes |
|---|---|---|
| student_id | INT PK AUTO_INCREMENT | |
| name | VARCHAR(100) NOT NULL | |
| age | INT NULLABLE | NULL = age unknown (edge case) |
| gender | VARCHAR(10) NULLABLE | NULL = not disclosed (edge case) |

### `courses`
| Column | Type | Notes |
|---|---|---|
| course_id | INT PK AUTO_INCREMENT | |
| course_name | VARCHAR(100) UNIQUE | Prevents duplicate courses |
| credits | INT DEFAULT 0 | 0 = audit/non-credit course (edge case) |

### `enrollment`
| Column | Type | Notes |
|---|---|---|
| enroll_id | INT PK AUTO_INCREMENT | |
| student_id | INT FK | References students |
| course_id | INT FK | References courses |
| enroll_date | DATE | |
| — | UNIQUE(student_id, course_id) | Prevents double enrollment |

### `exams`
| Column | Type | Notes |
|---|---|---|
| exam_id | INT PK AUTO_INCREMENT | |
| student_id | INT FK | References students |
| course_id | INT FK | References courses |
| exam_date | DATE | |

### `results`
| Column | Type | Notes |
|---|---|---|
| result_id | INT PK AUTO_INCREMENT | |
| exam_id | INT FK UNIQUE | One result per exam (1:1) |
| marks | INT CHECK (0–100) | 0 = scored zero (edge case) |
| grade | CHAR(2) | Stored; also computed dynamically in Q12 |

---

## 🚀 How to Run

**Prerequisites:** MySQL 8.0+ installed and running.

```bash
# Option 1 — mysql CLI
mysql -u root -p < student_enrollment_system.sql

# Option 2 — inside mysql shell
mysql -u root -p
source /path/to/student_enrollment_system.sql;

# Option 3 — MySQL Workbench
# File → Open SQL Script → student_enrollment_system.sql → Execute
```

---

## 📋 Queries Answered

| # | Question | Key Technique |
|---|---|---|
| Q1 | List all students | `SELECT`, `COALESCE` for NULL gender |
| Q2 | Show all courses | Simple `SELECT` |
| Q3 | Students in "Database Systems" | 3-table `JOIN` |
| Q4 | Count students per course | `LEFT JOIN` + `GROUP BY` + `COUNT` |
| Q5 | Exam marks with student & course | 4-table `JOIN` |
| Q6 | Highest scoring student | CTE + Windows Function `ROW_NUMBER()` |
| Q7 | Students not enrolled anywhere | `LEFT JOIN` + `IS NULL` |
| Q8 | Courses with no exams | `NOT EXISTS` subquery |
| Q9 | Average marks per course | `LEFT JOIN` + `AVG` + `IFNULL` |
| Q10 | Students with grade 'A' | `WHERE grade = 'A'` |
| Q11 | Exams in February | `BETWEEN '2024-02-01' AND '2024-02-29'` filter |
| Q12 | Marks → auto grade | `CASE WHEN` expression |
| Q13 | Student with most enrollments | CTE + `DENSE_RANK()` |

---


## 🔢 Grading Scale (Q12)

| Marks | Grade |
|---|---|
| 90 – 100 | A+ |
| 80 – 89 | A |
| 70 – 79 | B |
| 60 – 69 | C |
| 50 – 59 | D |
| 0 – 49 | F |

---

## 📈 Scalability & Optimisation Notes

### Indexes can be added
- `idx_student_name` on `students(name)` — fast name searches
- `idx_enroll_student`, `idx_enroll_course` on `enrollment` — join performance
- `idx_exam_date`, `idx_exam_student`, `idx_exam_course` on `exams`

### Further optimisations for production scale

| Area | Recommendation |
|---|---|
| **Partitioning** | Partition `exams` and `results` by `YEAR(exam_date)` once rows exceed ~1 M; use `RANGE` partitioning |
| **Materialised aggregates** | Pre-compute `avg_marks` and `total_enrolled` in a summary table updated via triggers or nightly jobs |
| **Full-text index** | Add `FULLTEXT(course_name)` if course search by keyword is needed |

### Partition example (for large deployments)
```sql
ALTER TABLE exams
    PARTITION BY RANGE (YEAR(exam_date)) (
        PARTITION p2023 VALUES LESS THAN (2024),
        PARTITION p2024 VALUES LESS THAN (2025),
        PARTITION p2025 VALUES LESS THAN (2026),
        PARTITION pFuture VALUES LESS THAN MAXVALUE
    );
```

---

## 🛠️ Technologies

- **MySQL 8.0+**
- SQL: DDL (CREATE, ALTER), DML (INSERT, UPDATE), DQL (SELECT with JOINs, subqueries, window functions)
- Handling Edge Cases
- Indexing

---

## 📝 License

This project is open-source and free to use for educational purposes.
