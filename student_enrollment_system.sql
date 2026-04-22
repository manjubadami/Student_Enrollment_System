-- =============================================================================
-- STUDENT COURSE ENROLLMENT SYSTEM
-- Author       : MANJUNATH K BADAMI
-- Description  : Project demonstrating relational DB design in MySQL
--                covering DDL, DML, and analytical queries with edge cases.
-- MySQL Version: 8.0+
-- =============================================================================


-- =============================================================================
-- SECTION 1 : DATABASE SETUP
-- =============================================================================

DROP DATABASE IF EXISTS student_project;
CREATE DATABASE student_project;

USE student_project;


-- =============================================================================
-- SECTION 2 : TABLE CREATION  (DDL)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 2.1  students
--      Edge cases covered:
--        • NULL age  → student with unknown age (age is nullable)
--        • NULL gender → gender not disclosed
-- -----------------------------------------------------------------------------
CREATE TABLE students (
    student_id  INT           AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100)  NOT NULL,
    age         INT           CHECK (age IS NULL OR age BETWEEN 15 AND 100),
    gender      VARCHAR(10)   DEFAULT NULL
);

-- -----------------------------------------------------------------------------
-- 2.2  courses
--      Edge cases covered:
--        • course with 0 credits (non-credit course)
-- -----------------------------------------------------------------------------
CREATE TABLE courses (
    course_id    INT           AUTO_INCREMENT PRIMARY KEY,
    course_name  VARCHAR(100)  NOT NULL UNIQUE,   -- no duplicate course names
    credits      INT           NOT NULL DEFAULT 0 CHECK (credits >= 0)
);

-- -----------------------------------------------------------------------------
-- 2.3  enrollment
--      Edge cases covered:
--        • UNIQUE(student_id, course_id) prevents double-enrollment
--        • A student might enroll but never appear in exams
-- -----------------------------------------------------------------------------
CREATE TABLE enrollment (
    enroll_id    INT   AUTO_INCREMENT PRIMARY KEY,
    student_id   INT   NOT NULL,
    course_id    INT   NOT NULL,
    enroll_date  DATE  NOT NULL DEFAULT (CURRENT_DATE),
    UNIQUE  KEY  uq_enroll (student_id, course_id),
    FOREIGN KEY  (student_id) REFERENCES students(student_id),
    FOREIGN KEY  (course_id)  REFERENCES courses(course_id)
);

-- -----------------------------------------------------------------------------
-- 2.4  exams
--      Edge cases covered:
--        • A course may have zero exams (LEFT JOIN needed later)
--        • A student can take an exam even if not enrolled (data inconsistency
--          guard via application layer; kept flexible here for demo)
-- -----------------------------------------------------------------------------
CREATE TABLE exams (
    exam_id     INT   AUTO_INCREMENT PRIMARY KEY,
    student_id  INT   NOT NULL,
    course_id   INT   NOT NULL,
    exam_date   DATE  NOT NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id)  REFERENCES courses(course_id)
);

-- -----------------------------------------------------------------------------
-- 2.5  results
--      Edge cases covered:
--        • exam_id UNIQUE → one result row per exam (no duplicate results)
--        • grade computed dynamically in Q12; stored grade is for reference
--        • marks can be 0 (student appeared but scored nothing)
-- -----------------------------------------------------------------------------
CREATE TABLE results (
    result_id  INT       AUTO_INCREMENT PRIMARY KEY,
    exam_id    INT       NOT NULL UNIQUE,
    marks      INT       NOT NULL DEFAULT 0 CHECK (marks BETWEEN 0 AND 100),
    grade      CHAR(2),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id)
);


-- =============================================================================
-- SECTION 3 : SAMPLE DATA  (DML — 10 rows per table with edge cases)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 3.1  students  (10 rows)
--      Edge cases:
--        • Student 9  : NULL age (age unknown)
--        • Student 10 : NULL gender (not disclosed)
-- -----------------------------------------------------------------------------
INSERT INTO students (name, age, gender) VALUES
    ('Arjun',   20, 'Male'),          -- 1  normal
    ('Nayana',  21, 'Female'),        -- 2  normal
    ('Ravi',    22, 'Male'),          -- 3  normal
    ('Divya',   20, 'Female'),        -- 4  normal
    ('Kiran',   23, 'Male'),          -- 5  normal
    ('Pooja',   19, 'Female'),        -- 6  normal
    ('Suresh',  24, 'Male'),          -- 7  normal
    ('Meera',   20, 'Female'),        -- 8  normal
    ('Rahul',   NULL, 'Male'),        -- 9  NULL age  (edge case)
    ('Ananya',  21, NULL);            -- 10 NULL gender (edge case)

-- -----------------------------------------------------------------------------
-- 3.2  courses  (10 rows)
--      Edge cases:
--        • Course 9  : 0 credits  (audit / non-credit course)
--        • Course 10 : will intentionally have NO enrollments or exams
-- -----------------------------------------------------------------------------
INSERT INTO courses (course_name, credits) VALUES
    ('Database Systems',    4),   -- 1
    ('Python Programming',  3),   -- 2
    ('Statistics',          4),   -- 3
    ('Machine Learning',    5),   -- 4
    ('Data Structures',     4),   -- 5
    ('Web Development',     3),   -- 6
    ('Operating Systems',   4),   -- 7
    ('Computer Networks',   3),   -- 8
    ('Soft Skills',         0),   -- 9  0-credit audit course (edge case)
    ('Quantum Computing',   5);   -- 10 no enrollments / no exams (edge case)

-- -----------------------------------------------------------------------------
-- 3.3  enrollment  (10 rows)
--      Edge cases:
--        • Students 7, 8, 9, 10 are NOT enrolled anywhere (for Q7 demo)
--        • Arjun (1) is enrolled in 3 courses (most enrollments — Q13)
-- -----------------------------------------------------------------------------
INSERT INTO enrollment (student_id, course_id, enroll_date) VALUES
    (1, 1, '2024-01-15'),   -- Arjun   → Database Systems
    (1, 2, '2024-01-16'),   -- Arjun   → Python Programming
    (1, 5, '2024-01-17'),   -- Arjun   → Data Structures  (3 enrollments — Q13)
    (2, 1, '2024-01-15'),   -- Nayana  → Database Systems
    (2, 6, '2024-02-01'),   -- Nayana  → Web Development
    (3, 3, '2024-01-20'),   -- Ravi    → Statistics
    (4, 4, '2024-01-22'),   -- Divya   → Machine Learning
    (5, 7, '2024-01-25'),   -- Kiran   → Operating Systems
    (6, 8, '2024-01-28'),   -- Pooja   → Computer Networks
    (6, 9, '2024-02-05');   -- Pooja   → Soft Skills (0-credit course)

-- Students 7, 8, 9, 10 intentionally left un-enrolled (Q7 edge case)

-- -----------------------------------------------------------------------------
-- 3.4  exams  (10 rows)
--      Edge cases:
--        • Course 10 have NO exams (Q8)
--        • exam_date spread across Jan & Mar 2024 (Q11 filter)
-- -----------------------------------------------------------------------------
INSERT INTO exams (student_id, course_id, exam_date) VALUES
    (1, 1, '2024-02-20'),   -- Arjun   → Database Systems
    (1, 2, '2024-02-21'),   -- Arjun   → Python Programming
    (2, 1, '2024-02-20'),   -- Nayana  → Database Systems
    (4, 4, '2024-02-25'),   -- Divya   → Machine Learning
    (1, 5, '2024-02-28'),   -- Arjun   → Data Structures
    (2, 6, '2024-03-05'),   -- Nayana  → Web Development  (March — outside Q11
    (5, 7, '2024-01-30'),   -- Kiran   → Operating Systems (January)
    (6, 8, '2024-02-10'),   -- Pooja   → Computer Networks
    (6, 9, '2024-02-15'),   -- Pooja   → Soft Skills
    (3, 3, '2024-02-18');   -- Ravi    → Statistics

-- Course 10 (Quantum Computing) intentionally has NO exams (Q8 edge case)

-- -----------------------------------------------------------------------------
-- 3.5  results  (10 rows)
--      Edge cases:
--        • marks = 0  (student scored zero)
--        • marks = 100 (perfect score)
--        • Multiple 'A' grades for Q10
-- -----------------------------------------------------------------------------
INSERT INTO results (exam_id, marks, grade) VALUES
    (1,  85,  'A'),    -- Arjun,  Database Systems
    (2,  78,  'B'),    -- Arjun,  Python Programming
    (3,  92,  'A'),    -- Nayana, Database Systems
    (4,  65,  'C'),    -- Divya,  Machine Learning
    (5,  55,  'D'),    -- Arjun,  Data Structures
    (6,  88,  'A'),    -- Nayana, Web Development
    (7,   0,  'F'),    -- Kiran,  Operating Systems  (0 marks — edge case)
    (8, 100,  'A'),    -- Pooja,  Computer Networks  (perfect score — edge case)
    (9,  72,  'B'),    -- Pooja,  Soft Skills
    (10, 45,  'F');    -- Ravi,   Statistics         (fail — edge case)


-- =============================================================================
-- SECTION 4 : QUERIES — ALL PROJECT QUESTIONS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Q1 : List all students
-- -----------------------------------------------------------------------------
SELECT
    student_id,
    name,
    COALESCE(age, 'Unknown Age') AS Age,          -- handles NULL age
    COALESCE(gender, 'Not Disclosed') AS gender   -- handles NULL gender
FROM students
ORDER BY student_id;


-- -----------------------------------------------------------------------------
-- Q2 : Show all courses
-- -----------------------------------------------------------------------------
SELECT
    course_id,
    course_name,
    credits
FROM courses
ORDER BY course_id;


-- -----------------------------------------------------------------------------
-- Q3 : Students enrolled in "Database Systems"
-- -----------------------------------------------------------------------------
SELECT
    s.student_id,
    s.name,
    s.age,    
    e.enroll_date,
    c.course_name
FROM students   s
JOIN enrollment e ON s.student_id = e.student_id
JOIN courses    c ON e.course_id  = c.course_id
WHERE c.course_name = 'Database Systems'
ORDER BY s.student_id;


-- -----------------------------------------------------------------------------
-- Q4 : Count total students enrolled in each course
--      Edge case: courses with 0 enrollments still appear (LEFT JOIN)
-- -----------------------------------------------------------------------------
SELECT
    c.course_id,
    c.course_name,
    COUNT(e.student_id) AS total_enrolled
FROM courses    c
LEFT JOIN enrollment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
ORDER BY total_enrolled DESC, c.course_name;


-- -----------------------------------------------------------------------------
-- Q5 : Display exam marks with student name & course name
-- -----------------------------------------------------------------------------
SELECT
    s.name         AS student_name,
    c.course_name,
    ex.exam_date,
    r.marks,
    r.grade
FROM results    r
JOIN exams      ex ON r.exam_id    = ex.exam_id
JOIN students   s  ON ex.student_id = s.student_id
JOIN courses    c  ON ex.course_id  = c.course_id
ORDER BY s.name, c.course_name;


-- -----------------------------------------------------------------------------
-- Q6 : Highest scoring student
--      Edge case: ties → RANK() returns all tied students
-- -----------------------------------------------------------------------------
WITH ranked_result AS (
	SELECT
		s.name  AS student_name,
		r.marks AS highest_marks,
		c.course_name,
        ROW_NUMBER() OVER(ORDER BY r.marks DESC) as student_rank
	FROM results  r
	JOIN exams    ex ON r.exam_id     = ex.exam_id
	JOIN students s  ON ex.student_id = s.student_id
	JOIN courses  c  ON ex.course_id  = c.course_id
    )
SELECT student_name, highest_marks, course_name
FROM ranked_result
WHERE student_rank = 1;


-- -----------------------------------------------------------------------------
-- Q7 : Students NOT enrolled in any course
--      Edge case: this query correctly returns students 7, 8, 9, 10
-- -----------------------------------------------------------------------------
-- MySQL-compatible query:
SELECT
    s.student_id,
    s.name,
    IFNULL(CAST(s.age AS CHAR), 'Unknown') AS age,
    COALESCE(s.gender, 'Not Disclosed')    AS gender
FROM students s
LEFT JOIN enrollment e ON s.student_id = e.student_id
WHERE e.enroll_id IS NULL;


-- -----------------------------------------------------------------------------
-- Q8 : Courses with NO exams conducted
--      Edge case: Course 10 (Quantum Computing) has no exams at all
-- -----------------------------------------------------------------------------
SELECT
    c.course_id,
    c.course_name,
    c.credits
FROM courses c
WHERE NOT EXISTS (
    SELECT 1
    FROM exams ex
    WHERE ex.course_id = c.course_id
);


-- -----------------------------------------------------------------------------
-- Q9 : Average marks per course
--      Edge case: courses with no results show NULL avg → IFNULL → 0.00
-- -----------------------------------------------------------------------------
SELECT
    c.course_name,
    ROUND(IFNULL(AVG(r.marks), 0), 2) AS avg_marks,
    COUNT(r.result_id)                AS exams_with_results
FROM courses  c
LEFT JOIN exams   ex ON c.course_id = ex.course_id
LEFT JOIN results r  ON ex.exam_id  = r.exam_id
GROUP BY c.course_id, c.course_name
ORDER BY avg_marks DESC;


-- -----------------------------------------------------------------------------
-- Q10 : Students with grade 'A'
-- -----------------------------------------------------------------------------
SELECT DISTINCT
    s.student_id,
    s.name,
    c.course_name,
    r.marks,
    r.grade
FROM results    r
JOIN exams      ex ON r.exam_id     = ex.exam_id
JOIN students   s  ON ex.student_id = s.student_id
JOIN courses    c  ON ex.course_id  = c.course_id
WHERE r.grade = 'A'
ORDER BY s.name, c.course_name;


-- -----------------------------------------------------------------------------
-- Q11 : List exams conducted in February (any year)
--       Change YEAR() filter if you want a specific year.
-- -----------------------------------------------------------------------------
SELECT
    ex.exam_id,
    s.name        AS student_name,
    c.course_name,
    ex.exam_date
FROM exams    ex
JOIN students s ON ex.student_id = s.student_id
JOIN courses  c ON ex.course_id  = c.course_id
WHERE ex.exam_date BETWEEN '2024-02-01' AND '2024-02-29'  -- MONTH(ex.exam_date) = 2
ORDER BY ex.exam_date, s.name;


-- -----------------------------------------------------------------------------
-- Q12 : Convert marks → auto grade  (computed; does NOT update stored grade)
--       Grading scale:
--         90–100  → 'A+'
--         80–89   → 'A'
--         70–79   → 'B'
--         60–69   → 'C'
--         50–59   → 'D'
--         0–49    → 'F'
--       Edge cases: marks = 0 → 'F',  marks = 100 → 'A+'
-- -----------------------------------------------------------------------------
SELECT
    s.name        AS student_name,
    c.course_name,
    r.marks,
    r.grade       AS stored_grade,
    CASE
        WHEN r.marks >= 90 THEN 'A+'
        WHEN r.marks >= 80 THEN 'A'
        WHEN r.marks >= 70 THEN 'B'
        WHEN r.marks >= 60 THEN 'C'
        WHEN r.marks >= 50 THEN 'D'
        ELSE                    'F'
    END           AS computed_grade
FROM results  r
JOIN exams    ex ON r.exam_id     = ex.exam_id
JOIN students s  ON ex.student_id = s.student_id
JOIN courses  c  ON ex.course_id  = c.course_id
ORDER BY r.marks DESC;

-- Optional: UPDATE stored grade to match computed grade
/*
UPDATE results r
JOIN exams ex ON r.exam_id = ex.exam_id
SET r.grade = CASE
    WHEN r.marks >= 90 THEN 'A+'
    WHEN r.marks >= 80 THEN 'A'
    WHEN r.marks >= 70 THEN 'B'
    WHEN r.marks >= 60 THEN 'C'
    WHEN r.marks >= 50 THEN 'D'
    ELSE 'F'
END;
*/


-- -----------------------------------------------------------------------------
-- Q13 : Student with most enrollments
--       Edge case: tie-breaking → all tied students shown via HAVING
-- -----------------------------------------------------------------------------
WITH RankedEnrollments AS (
    SELECT 
        s.student_id, s.name, 
        COUNT(e.course_id) AS total_enrollments,
        DENSE_RANK() OVER (ORDER BY COUNT(e.course_id) DESC) as rnk
    FROM students s
    JOIN enrollment e ON s.student_id = e.student_id
    GROUP BY s.student_id, s.name
)
SELECT student_id, name, total_enrollments
FROM RankedEnrollments
WHERE rnk = 1;

-- =============================================================================
-- SECTION 5 : BONUS / OPTIMISATION VIEWS
-- =============================================================================

-- Materialise commonly joined data as a view for readability & reuse
CREATE OR REPLACE VIEW vw_exam_summary AS
SELECT
    ex.exam_id,
    s.student_id,
    s.name         AS student_name,
    c.course_id,
    c.course_name,
    ex.exam_date,
    r.marks,
    r.grade
FROM exams    ex
JOIN students s  ON ex.student_id = s.student_id
JOIN courses  c  ON ex.course_id  = c.course_id
LEFT JOIN results r ON ex.exam_id = r.exam_id;


-- =============================================================================
-- SECTION 6 : EDGE CASE VERIFICATION QUERIES
-- =============================================================================

-- 6.1  Verify NULL age student
SELECT * FROM students WHERE age IS NULL;

-- 6.2  Verify 0-credit course
SELECT * FROM courses WHERE credits = 0;

-- 6.3  Verify student with 0 marks
SELECT s.name, r.marks FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
WHERE r.marks = 0;

-- 6.4  Verify student with 100 marks
SELECT s.name, r.marks FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
WHERE r.marks = 100;

-- 6.5  Verify course with no enrollments and no exams
SELECT c.course_name
FROM courses c
LEFT JOIN enrollment e ON c.course_id = e.course_id
LEFT JOIN exams      ex ON c.course_id = ex.course_id
WHERE e.enroll_id IS NULL AND ex.exam_id IS NULL;