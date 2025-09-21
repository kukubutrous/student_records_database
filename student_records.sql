-- student_records.sql
-- MySQL schema for a Student Records system
-- Save as: student_records.sql
-- Run in MySQL: SOURCE student_records.sql; or run the file in MySQL Workbench

-- ----------------------------------------------------------------------
-- Clean up (safe to run multiple times)
-- ----------------------------------------------------------------------
DROP DATABASE IF EXISTS student_records;
CREATE DATABASE student_records CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_records;

-- ----------------------------------------------------------------------
-- Table: departments
-- One department has many courses and many instructors
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS departments;
CREATE TABLE departments (
  dept_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  code VARCHAR(10) NOT NULL UNIQUE,
  building VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: persons (shared base info for students and instructors)
-- We use a persons table to avoid duplicated name/address fields.
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS persons;
CREATE TABLE persons (
  person_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(30),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: students (1-to-1 with persons)
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS students;
CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  person_id INT NOT NULL UNIQUE, -- one-to-one relation
  student_number VARCHAR(30) NOT NULL UNIQUE,
  enrollment_date DATE NOT NULL,
  status ENUM('active','suspended','graduated','withdrawn') NOT NULL DEFAULT 'active',
  current_year TINYINT UNSIGNED CHECK (current_year BETWEEN 1 AND 8),
  gpa DECIMAL(3,2) DEFAULT NULL CHECK (gpa >= 0 AND gpa <= 4.00),
  CONSTRAINT fk_students_person FOREIGN KEY (person_id) REFERENCES persons(person_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: instructors (many instructors -> one department); 1-to-1 with persons
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS instructors;
CREATE TABLE instructors (
  instructor_id INT AUTO_INCREMENT PRIMARY KEY,
  person_id INT NOT NULL UNIQUE,
  dept_id INT NOT NULL,
  hire_date DATE,
  title VARCHAR(100),
  CONSTRAINT fk_instructors_person FOREIGN KEY (person_id) REFERENCES persons(person_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_instructors_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: courses
-- Many courses belong to one department. A course can be taught by multiple instructors (via course_instructors).
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS courses;
CREATE TABLE courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  dept_id INT NOT NULL,
  code VARCHAR(16) NOT NULL,        -- e.g., IT101
  title VARCHAR(200) NOT NULL,
  credits TINYINT UNSIGNED NOT NULL CHECK (credits BETWEEN 0 AND 10),
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (dept_id, code),
  CONSTRAINT fk_courses_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: course_instructors (many-to-many between courses and instructors)
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS course_instructors;
CREATE TABLE course_instructors (
  course_id INT NOT NULL,
  instructor_id INT NOT NULL,
  assigned_date DATE DEFAULT CURRENT_DATE,
  PRIMARY KEY (course_id, instructor_id),
  CONSTRAINT fk_ci_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ci_instructor FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: semesters
-- Keeps semesters/terms to which enrollments belong
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS semesters;
CREATE TABLE semesters (
  semester_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE, -- e.g., "Fall 2025"
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  CHECK (end_date >= start_date)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: enrollments (many-to-many between students and courses)
-- Records grades, status and the semester
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS enrollments;
CREATE TABLE enrollments (
  enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  course_id INT NOT NULL,
  semester_id INT NOT NULL,
  enroll_date DATE DEFAULT CURRENT_DATE,
  status ENUM('enrolled','completed','dropped','withdrawn') NOT NULL DEFAULT 'enrolled',
  grade VARCHAR(4), -- e.g., A, A-, B+, or numeric as string
  grade_points DECIMAL(4,2) DEFAULT NULL CHECK (grade_points >= 0),
  UNIQUE (student_id, course_id, semester_id),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_enroll_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_enroll_semester FOREIGN KEY (semester_id) REFERENCES semesters(semester_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: addresses (one-to-many: a person can have many addresses, but a student may have exactly one primary)
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS addresses;
CREATE TABLE addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  person_id INT NOT NULL,
  type ENUM('home','term','other') DEFAULT 'home',
  line1 VARCHAR(255) NOT NULL,
  line2 VARCHAR(255),
  city VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(100) DEFAULT 'Kenya',
  CONSTRAINT fk_addresses_person FOREIGN KEY (person_id) REFERENCES persons(person_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Table: guardians (parent/guardian contact for student) - one student may have multiple guardians
-- ----------------------------------------------------------------------
DROP TABLE IF EXISTS guardians;
CREATE TABLE guardians (
  guardian_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  name VARCHAR(200) NOT NULL,
  relation VARCHAR(50),
  phone VARCHAR(30),
  email VARCHAR(255),
  CONSTRAINT fk_guardian_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- Indexes for quick lookups
-- ----------------------------------------------------------------------
CREATE INDEX idx_students_student_number ON students(student_number);
CREATE INDEX idx_persons_email ON persons(email);
CREATE INDEX idx_courses_code ON courses(code);
CREATE INDEX idx_enrollments_student ON enrollments(student_id);

-- ----------------------------------------------------------------------
-- Sample data (optional) - remove if you prefer a blank DB
-- ----------------------------------------------------------------------
INSERT INTO departments (name, code, building) VALUES
  ('Computer Science & IT','CSIT','Kabarak Building A'),
  ('Business & Economics','BUS','Business Block');

INSERT INTO persons (first_name, last_name, date_of_birth, email, phone) VALUES
  ('Butrous','Ibrahim','2003-05-12','kukubutrous@gmail.com','+254700000005'),
  ('Alice','Mwangi','1998-09-02','alice.mwangi@example.com','+254700000001'),
  ('Dr','Kiptoo','1975-01-10','k.kiptoo@kabarak.ac.ke','+254700000002');

-- students (links to persons)
INSERT INTO students (person_id, student_number, enrollment_date, status, current_year) VALUES
  (1, 'IT2023001', '2022-09-01', 'active', 3),
  (2, 'IT2024002', '2023-09-01', 'active', 2);

-- instructors
INSERT INTO instructors (person_id, dept_id, hire_date, title) VALUES
  (3, 1, '2010-03-01', 'Senior Lecturer');

-- courses
INSERT INTO courses (dept_id, code, title, credits, description) VALUES
  (1, 'IT101', 'Introduction to Programming', 3, 'Basics of programming in C++ and Python'),
  (1, 'IT201', 'Data Structures & Algorithms', 4, 'Core data structures and algorithm analysis');

-- assign instructor to courses
INSERT INTO course_instructors (course_id, instructor_id) VALUES
  (1, 1),
  (2, 1);

-- semesters
INSERT INTO semesters (name, start_date, end_date) VALUES
  ('Fall 2024','2024-09-01','2024-12-20'),
  ('Spring 2025','2025-01-15','2025-05-15');

-- sample enrollments
INSERT INTO enrollments (student_id, course_id, semester_id, enroll_date, status, grade, grade_points) VALUES
  (1, 1, 1, '2024-09-05', 'completed', 'A', 4.00),
  (1, 2, 1, '2024-09-05', 'enrolled', NULL, NULL),
  (2, 1, 1, '2024-09-05', 'enrolled', NULL, NULL);

-- addresses
INSERT INTO addresses (person_id, type, line1, city, postal_code, country) VALUES
  (1, 'home', 'P.O. Box 123', 'Nakuru', '20157', 'Kenya'),
  (2, 'home', 'P.O. Box 456', 'Nairobi', '00100', 'Kenya');

-- guardians
INSERT INTO guardians (student_id, name, relation, phone, email) VALUES
  (1, 'Ibrahim Musa', 'Father', '+254700111222', 'ibrahim.musa@example.com');

-- ----------------------------------------------------------------------
-- Example queries you might run to verify relationships
-- ----------------------------------------------------------------------
-- 1) List student enrollments with course titles and semester
SELECT s.student_number, p.first_name, p.last_name, c.code, c.title, sem.name, e.status, e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN persons p ON s.person_id = p.person_id
JOIN courses c ON e.course_id = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
ORDER BY s.student_number, sem.start_date;

-- 2) Get courses taught by an instructor
SELECT i.instructor_id, per.first_name, per.last_name, c.code, c.title
FROM course_instructors ci
JOIN instructors i ON ci.instructor_id = i.instructor_id
JOIN persons per ON i.person_id = per.person_id
JOIN courses c ON ci.course_id = c.course_id
WHERE i.instructor_id = 1;

