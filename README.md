# Database Final Project ReadMe

## Overview

This project somewhat models a university registration database in MySQL. It tracks students, instructors, courses, and sections. It also tracks enrollments and where instructors are assigned as well as grades, prerequisits and advising.

---

## Design

The below ER diagram has many relationships like takes links students to sections and stores grades, teaches links instructors to sections, and a section is identified by course_id, sec_id, semester, and section_year all together.
![ER Diagram](ER.png)

## Project Files

`create_tables.sql` - Creates the tables the primary keys the foreign keys and the check constraints.

`data.sql` - Populates the tables with sample university data.

`stored_procedures.sql` - THis file has 16 stored procedures for instructor, student, and section CRUD operations, along with student enrollment, instructor assignment, withdrawal, and grade management.

`CURD.sql` - Contains examples for instructor, student, and section operations, plus enrollment, instructor assignment, withdrawal, and grading.

`dbProject.pdf` - Lists what we need to do to comlpete the phases of the assignment.

`stored_procedures.sql` - Contains stored procedures and functions for CRUD operations, student enrollment, instructor assignments, grade management, advising, prerequisites, user authentication, and statistical reporting.

`app.py` - Contains the Flask backend, database connections, authentication, and application routes.

`templates/` - Contains the HTML templates for the login page and administrator, instructor, and student dashboards.

## Running the Application

Install the required Python dependencies:

```sh
pip install -r requirements.txt
```

Create a `.env` file in the project directory with the following database configuration:

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=universityDB
DB_PORT=3306
```

Adjust these values to match your local MySQL or MariaDB configuration.

Make sure the database server is running, then start the Flask application:

```sh
python3 app.py
```

Open http://127.0.0.1:5000 in your web browser and sign in using one of the demo accounts.

## MySQL Setup

Open a terminal in the project folder and connect using a MySQL account that can create a database. Replace `YOUR_MYSQL_USER` with your username.

```sh
mysql -u YOUR_MYSQL_USER -p
```

In the MySQL prompt, create a fresh database. Choose an unused name if `university_demo` already exists.

```sql
CREATE DATABASE universityDB;
USE universityDB;
SOURCE create_tables.sql;
SOURCE data.sql;
SOURCE stored_procedures.sql;
```

Check that the sample sections, teaching assignments, and enrollments loaded.

```sql
SELECT COUNT(*) AS sections FROM section;
SELECT COUNT(*) AS teaching_assignments FROM teaches;
SELECT COUNT(*) AS enrollments FROM takes;
```

## Stored Procedures

Retrieve an instructor:
```sql
CALL read_instructor('10001');
```

Retrieve a student:
```sql
CALL read_student('20001');
```

Retrieve a specific course section:
```sql
CALL read_section('CS30002', '1', 'Fall', 2026);
```

Assign a grade to a student:
```sql
CALL record_grade('20001', 'CS10001', '1', 'Fall', 2026, 'A');
```

Withdraw a student from a course:

```sql
CALL withdraw_student('20001', 'CS10001', '1', 'Fall', 2026);
```

## Demo Accounts

The following accounts are provided to test the three user roles in the university registration system.

| Role | Username | Password |
|---|---|---|
| Administrator | admin | admin123 |
| Instructor | ajohnson@kent.edu | password123 |
| Student | etaylor@kent.edu | password123 |

These accounts are intended for demonstration and testing purposes only.

## Additional Reporting Procedures

The following five stored procedures provide statistical reports for the university database.

To connect to MySQL using XAMPP on macOS, run:

```sh
/Applications/XAMPP/xamppfiles/bin/mysql --no-defaults --protocol=socket --socket=/Applications/XAMPP/xamppfiles/var/mysql/mysql.sock -u root
```

Select the database:

```sql
USE universityDB;
```

### 1. Average grade by department

```sql
CALL average_grade_by_department();
```

### 2. Average course grade within a semester range

```sql
CALL average_course_grade('CS10001', 20262, 20264);
```

Semester numbers are represented by the year followed by a semester identifier: Winter (1), Spring (2), Summer (3), and Fall (4).

### 3. Best and worst performing sections for a semester

```sql
CALL best_worst_classes('Spring', 2026);
```

### 4. Total number of students in a department

```sql
CALL students_by_department('Comp. Sci.');
```

### 5. Number of unique enrolled students in a department for a semester

```sql
CALL enrolled_students_by_department('Comp. Sci.', 'Fall', 2026);
```

The XAMPP connection command is specific to macOS. Users on other operating systems can connect using their local MySQL client and execute the same SQL procedures.