# student_records_database
# 🎓 Student Records Database Management System  

## 📌 Project Description  
This project is a **relational database system** designed to manage student records at a university.  
It demonstrates the use of **MySQL** to create structured tables, enforce constraints, and define relationships between entities such as students, courses, and enrollments.  

The database ensures **data integrity, consistency, and scalability** for managing academic records.  

---

## 🎯 Objectives  
- Design a relational database schema for managing student records.  
- Use **PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE** constraints.  
- Define relationships:
  - One-to-Many → Departments to Students  
  - Many-to-Many → Students and Courses (via Enrollments table)  
- Provide a `.sql` script to recreate the database.  

---

## 🗄️ Database Schema  

### Entities & Relationships
- **Students** – stores student personal and academic info.  
- **Departments** – academic departments in the university.  
- **Courses** – courses offered by departments.  
- **Enrollments** – link table showing which student is enrolled in which course.  
- **Lecturers** – faculty teaching different courses.  

### ERD (Conceptual Overview)  
