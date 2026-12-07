
DELIMITER //
-- CRUD instructor

DROP PROCEDURE IF EXISTS create_instructor//

CREATE PROCEDURE create_instructor(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dept_name VARCHAR(20),
    IN p_salary DECIMAL(8,2),
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    INSERT INTO instructor (
        ID, first_name, middle_initial, last_name,
        dept_name, salary,
        instructor_dob_day, instructor_dob_month,
        instructor_dob_year, phone_number, email,
        street, city, state, zip
    )
    VALUES (
        p_id, p_first_name, p_middle_initial,
        p_last_name, p_dept_name, p_salary,
        p_dob_day, p_dob_month, p_dob_year,
        p_phone, p_email, p_street,
        p_city, p_state, p_zip
    );
END//

DROP PROCEDURE IF EXISTS read_instructor//

CREATE PROCEDURE read_instructor(
    IN p_id VARCHAR(5)
)
BEGIN
    SELECT *
    FROM instructor
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_instructor_salary//

CREATE PROCEDURE update_instructor_salary(
    IN p_id VARCHAR(5),
    IN p_salary DECIMAL(8,2)
)
BEGIN
    UPDATE instructor
    SET salary = p_salary
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS delete_instructor//

CREATE PROCEDURE delete_instructor(
    IN p_id VARCHAR(5)
)
BEGIN
    IF EXISTS (
        SELECT * FROM teaches WHERE ID = p_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete instructor teaching a section';
    ELSE
        DELETE FROM instructor
        WHERE ID = p_id;
    END IF;
END//

-- CRUD student

DROP PROCEDURE IF EXISTS create_student//

CREATE PROCEDURE create_student(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dept_name VARCHAR(20),
    IN p_tot_cred INT,
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    INSERT INTO student (
        ID, first_name, middle_initial, last_name,
        dept_name, tot_cred,
        student_dob_day, student_dob_month,
        student_dob_year, phone_number, email,
        street, city, state, zip
    )
    VALUES (
        p_id, p_first_name, p_middle_initial,
        p_last_name, p_dept_name, p_tot_cred,
        p_dob_day, p_dob_month, p_dob_year,
        p_phone, p_email, p_street,
        p_city, p_state, p_zip
    );
END//

DROP PROCEDURE IF EXISTS read_student//

CREATE PROCEDURE read_student(
    IN p_id VARCHAR(5)
)
BEGIN
    SELECT *
    FROM student
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_student_credits//

CREATE PROCEDURE update_student_credits(
    IN p_id VARCHAR(5),
    IN p_tot_cred INT
)
BEGIN
    UPDATE student
    SET tot_cred = p_tot_cred
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS delete_student//

CREATE PROCEDURE delete_student(
    IN p_id VARCHAR(5)
)
BEGIN
    IF EXISTS (
        SELECT * FROM takes WHERE ID = p_id
    ) OR EXISTS (
        SELECT * FROM advisor WHERE s_ID = p_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete student with active records';
    ELSE
        DELETE FROM student
        WHERE ID = p_id;
    END IF;
END//

-- CRUD Section

DROP PROCEDURE IF EXISTS create_section//

CREATE PROCEDURE create_section(
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT,
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7),
    IN p_time_slot_id VARCHAR(4)
)
BEGIN
    INSERT INTO section (
        course_id, sec_id, semester,
        section_year, building, room_number,
        time_slot_id
    )
    VALUES (
        p_course_id, p_sec_id, p_semester,
        p_year, p_building, p_room_number,
        p_time_slot_id
    );
END//

DROP PROCEDURE IF EXISTS read_section//

CREATE PROCEDURE read_section(
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT *
    FROM section
    WHERE course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND section_year = p_year;
END//

DROP PROCEDURE IF EXISTS update_section_room//

CREATE PROCEDURE update_section_room(
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT,
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7)
)
BEGIN
    UPDATE section
    SET building = p_building,
        room_number = p_room_number
    WHERE course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND section_year = p_year;
END//

DROP PROCEDURE IF EXISTS delete_section//

CREATE PROCEDURE delete_section(
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    IF EXISTS (
        SELECT * FROM takes
        WHERE course_id = p_course_id
          AND sec_id = p_sec_id
          AND semester = p_semester
          AND takes_year = p_year
    ) OR EXISTS (
        SELECT * FROM teaches
        WHERE course_id = p_course_id
          AND sec_id = p_sec_id
          AND semester = p_semester
          AND teaches_year = p_year
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete section with active records';
    ELSE
        DELETE FROM section
        WHERE course_id = p_course_id
          AND sec_id = p_sec_id
          AND semester = p_semester
          AND section_year = p_year;
    END IF;
END//

-- CRUD course

DROP PROCEDURE IF EXISTS create_course//

CREATE PROCEDURE create_course(
    IN p_course_id VARCHAR(8),
    IN p_title VARCHAR(50),
    IN p_dept_name VARCHAR(20),
    IN p_credits INT
)
BEGIN
    INSERT INTO course (
        course_id, title, dept_name, credits
    )
    VALUES (
        p_course_id, p_title, p_dept_name, p_credits
    );
END//

DROP PROCEDURE IF EXISTS read_course//

CREATE PROCEDURE read_course(
    IN p_course_id VARCHAR(8)
)
BEGIN
    SELECT *
    FROM course
    WHERE course_id = p_course_id;
END//

DROP PROCEDURE IF EXISTS update_course//

CREATE PROCEDURE update_course(
    IN p_course_id VARCHAR(8),
    IN p_title VARCHAR(50),
    IN p_dept_name VARCHAR(20),
    IN p_credits INT
)
BEGIN
    UPDATE course
    SET title = p_title,
        dept_name = p_dept_name,
        credits = p_credits
    WHERE course_id = p_course_id;
END//

DROP PROCEDURE IF EXISTS delete_course//

CREATE PROCEDURE delete_course(
    IN p_course_id VARCHAR(8)
)
BEGIN
    IF EXISTS (
        SELECT * FROM section
        WHERE course_id = p_course_id
    ) OR EXISTS (
        SELECT * FROM prereq
        WHERE course_id = p_course_id
           OR prereq_id = p_course_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete course with active records';
    ELSE
        DELETE FROM course
        WHERE course_id = p_course_id;
    END IF;
END//

-- enroll student

DROP PROCEDURE IF EXISTS enroll_student//

CREATE PROCEDURE enroll_student(
    IN p_student_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    INSERT INTO takes (
        ID, course_id, sec_id, semester,
        takes_year, grade
    )
    VALUES (
        p_student_id, p_course_id,
        p_sec_id, p_semester, p_year, NULL
    );
END//

-- assign instructor

DROP PROCEDURE IF EXISTS assign_instructor//

CREATE PROCEDURE assign_instructor(
    IN p_instructor_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    INSERT INTO teaches (
        ID, course_id, sec_id,
        semester, teaches_year
    )
    VALUES (
        p_instructor_id, p_course_id,
        p_sec_id, p_semester, p_year
    );
END//

-- change instructor

DROP PROCEDURE IF EXISTS modify_instructor_assignment//

CREATE PROCEDURE modify_instructor_assignment(
    IN p_old_instructor_id VARCHAR(5),
    IN p_new_instructor_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    UPDATE teaches
    SET ID = p_new_instructor_id
    WHERE ID = p_old_instructor_id
      AND course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND teaches_year = p_year;
END//

-- remove instructor

DROP PROCEDURE IF EXISTS remove_instructor_assignment//

CREATE PROCEDURE remove_instructor_assignment(
    IN p_instructor_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    DELETE FROM teaches
    WHERE ID = p_instructor_id
      AND course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND teaches_year = p_year;
END//

-- drop student

DROP PROCEDURE IF EXISTS withdraw_student//

CREATE PROCEDURE withdraw_student(
    IN p_student_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    DELETE FROM takes
    WHERE ID = p_student_id
      AND course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND takes_year = p_year;
END//

-- grade

DROP PROCEDURE IF EXISTS record_grade//

CREATE PROCEDURE record_grade(
    IN p_student_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT,
    IN p_grade VARCHAR(2)
)
BEGIN
    UPDATE takes
    SET grade = p_grade
    WHERE ID = p_student_id
      AND course_id = p_course_id
      AND sec_id = p_sec_id
      AND semester = p_semester
      AND takes_year = p_year;
END//

-- CRUD classroom

DROP PROCEDURE IF EXISTS create_classroom//

CREATE PROCEDURE create_classroom(
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7),
    IN p_capacity INT
)
BEGIN
    INSERT INTO classroom (
        building, room_number, capacity
    )
    VALUES (
        p_building, p_room_number, p_capacity
    );
END//

DROP PROCEDURE IF EXISTS read_classroom//

CREATE PROCEDURE read_classroom(
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7)
)
BEGIN
    SELECT *
    FROM classroom
    WHERE building = p_building
      AND room_number = p_room_number;
END//

DROP PROCEDURE IF EXISTS update_classroom//

CREATE PROCEDURE update_classroom(
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7),
    IN p_capacity INT
)
BEGIN
    UPDATE classroom
    SET capacity = p_capacity
    WHERE building = p_building
      AND room_number = p_room_number;
END//

DROP PROCEDURE IF EXISTS delete_classroom//

CREATE PROCEDURE delete_classroom(
    IN p_building VARCHAR(15),
    IN p_room_number VARCHAR(7)
)
BEGIN
    IF EXISTS (
        SELECT * FROM section
        WHERE building = p_building
          AND room_number = p_room_number
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete classroom assigned to a section';
    ELSE
        DELETE FROM classroom
        WHERE building = p_building
          AND room_number = p_room_number;
    END IF;
END//

-- CRUD department

DROP PROCEDURE IF EXISTS create_department//

CREATE PROCEDURE create_department(
    IN p_dept_name VARCHAR(20),
    IN p_building VARCHAR(15),
    IN p_budget DECIMAL(12,2),
    IN p_college VARCHAR(60),
    IN p_phone VARCHAR(12)
)
BEGIN
    INSERT INTO department (
        dept_name, building, budget, college, phone
    )
    VALUES (
        p_dept_name, p_building, p_budget, p_college, p_phone
    );
END//

DROP PROCEDURE IF EXISTS read_department//

CREATE PROCEDURE read_department(
    IN p_dept_name VARCHAR(20)
)
BEGIN
    SELECT *
    FROM department
    WHERE dept_name = p_dept_name;
END//

DROP PROCEDURE IF EXISTS update_department//

CREATE PROCEDURE update_department(
    IN p_dept_name VARCHAR(20),
    IN p_building VARCHAR(15),
    IN p_budget DECIMAL(12,2),
    IN p_college VARCHAR(60),
    IN p_phone VARCHAR(12)
)
BEGIN
    UPDATE department
    SET building = p_building,
        budget = p_budget,
        college = p_college,
        phone = p_phone
    WHERE dept_name = p_dept_name;
END//

DROP PROCEDURE IF EXISTS delete_department//

CREATE PROCEDURE delete_department(
    IN p_dept_name VARCHAR(20)
)
BEGIN
    IF EXISTS (
        SELECT * FROM instructor
        WHERE dept_name = p_dept_name
    ) OR EXISTS (
        SELECT * FROM student
        WHERE dept_name = p_dept_name
    ) OR EXISTS (
        SELECT * FROM course
        WHERE dept_name = p_dept_name
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete department with active records';
    ELSE
        DELETE FROM department
        WHERE dept_name = p_dept_name;
    END IF;
END//

-- CRUD time slot

DROP PROCEDURE IF EXISTS create_time_slot//

CREATE PROCEDURE create_time_slot(
    IN p_time_slot_id VARCHAR(4),
    IN p_day VARCHAR(1),
    IN p_start_hr INT,
    IN p_start_min INT,
    IN p_end_hr INT,
    IN p_end_min INT
)
BEGIN
    INSERT INTO time_slot (
        time_slot_id, time_slot_day,
        start_hr, start_min,
        end_hr, end_min
    )
    VALUES (
        p_time_slot_id, p_day,
        p_start_hr, p_start_min,
        p_end_hr, p_end_min
    );
END//

DROP PROCEDURE IF EXISTS read_time_slot//

CREATE PROCEDURE read_time_slot(
    IN p_time_slot_id VARCHAR(4)
)
BEGIN
    SELECT *
    FROM time_slot
    WHERE time_slot_id = p_time_slot_id;
END//

DROP PROCEDURE IF EXISTS update_time_slot//

CREATE PROCEDURE update_time_slot(
    IN p_time_slot_id VARCHAR(4),
    IN p_old_day VARCHAR(1),
    IN p_old_start_hr INT,
    IN p_old_start_min INT,
    IN p_new_day VARCHAR(1),
    IN p_new_start_hr INT,
    IN p_new_start_min INT,
    IN p_end_hr INT,
    IN p_end_min INT
)
BEGIN
    UPDATE time_slot
    SET time_slot_day = p_new_day,
        start_hr = p_new_start_hr,
        start_min = p_new_start_min,
        end_hr = p_end_hr,
        end_min = p_end_min
    WHERE time_slot_id = p_time_slot_id
      AND time_slot_day = p_old_day
      AND start_hr = p_old_start_hr
      AND start_min = p_old_start_min;
END//

DROP PROCEDURE IF EXISTS delete_time_slot//

CREATE PROCEDURE delete_time_slot(
    IN p_time_slot_id VARCHAR(4),
    IN p_day VARCHAR(1),
    IN p_start_hr INT,
    IN p_start_min INT
)
BEGIN
    IF EXISTS (
        SELECT * FROM section
        WHERE time_slot_id = p_time_slot_id
    ) AND (
        SELECT COUNT(*) FROM time_slot
        WHERE time_slot_id = p_time_slot_id
    ) <= 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete time slot assigned to a section';
    ELSE
        DELETE FROM time_slot
        WHERE time_slot_id = p_time_slot_id
          AND time_slot_day = p_day
          AND start_hr = p_start_hr
          AND start_min = p_start_min;
    END IF;
END//

-- Aditional queries

-- Grade conversion function for the queries below it

DROP FUNCTION IF EXISTS grade_points//

CREATE FUNCTION grade_points(p_grade VARCHAR(2))
RETURNS DECIMAL(2,1)
DETERMINISTIC
NO SQL
BEGIN
    RETURN CASE p_grade
        WHEN 'A+' THEN 4.0
        WHEN 'A'  THEN 4.0
        WHEN 'A-' THEN 3.7
        WHEN 'B+' THEN 3.3
        WHEN 'B'  THEN 3.0
        WHEN 'B-' THEN 2.7
        WHEN 'C+' THEN 2.3
        WHEN 'C'  THEN 2.0
        WHEN 'C-' THEN 1.7
        WHEN 'D+' THEN 1.3
        WHEN 'D'  THEN 1.0
        WHEN 'D-' THEN 0.7
        WHEN 'F'  THEN 0.0
        ELSE NULL
    END;
END//


-- Average graded based on department

DROP PROCEDURE IF EXISTS average_grade_by_department//

CREATE PROCEDURE average_grade_by_department()
BEGIN
    SELECT course.dept_name,
        AVG(grade_points(takes.grade)) AS average_grade
    FROM course
    JOIN takes ON course.course_id = takes.course_id
    WHERE takes.grade IS NOT NULL
    GROUP BY course.dept_name;
END//


-- Average grade of a class across a range of semesters

DROP PROCEDURE IF EXISTS average_course_grade//

CREATE PROCEDURE average_course_grade(
    IN p_course_id VARCHAR(8),
    IN p_start_term INT,
    IN p_end_term INT
)
BEGIN
    SELECT AVG(grade_points(grade)) AS average_grade
    FROM takes
    WHERE course_id = p_course_id
      AND takes_year * 10 +
          FIELD(semester, 'Winter', 'Spring', 'Summer', 'Fall')
          BETWEEN p_start_term AND p_end_term;
END//


-- Shows the best and worst performing classes (based on grades) for a selected semester

DROP PROCEDURE IF EXISTS best_worst_classes//

CREATE PROCEDURE best_worst_classes(
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT course_id, sec_id,
        AVG(grade_points(grade)) AS average_grade
    FROM takes
    WHERE semester = p_semester
      AND takes_year = p_year
      AND grade_points(grade) IS NOT NULL
    GROUP BY course_id, sec_id
    ORDER BY average_grade DESC, course_id, sec_id
    LIMIT 1;

    SELECT course_id, sec_id,
        AVG(grade_points(grade)) AS average_grade
    FROM takes
    WHERE semester = p_semester
      AND takes_year = p_year
      AND grade_points(grade) IS NOT NULL
    GROUP BY course_id, sec_id
    ORDER BY average_grade ASC, course_id, sec_id
    LIMIT 1;
END//


-- Shows the total number of students (past and current) according to the department

DROP PROCEDURE IF EXISTS students_by_department//

CREATE PROCEDURE students_by_department(
    IN p_dept_name VARCHAR(20)
)
BEGIN
    SELECT COUNT(*) AS total_students
    FROM student
    WHERE dept_name = p_dept_name;
END//


-- Shows the total number of students currently enrolled according to the department

DROP PROCEDURE IF EXISTS enrolled_students_by_department//

CREATE PROCEDURE enrolled_students_by_department(
    IN p_dept_name VARCHAR(20),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT COUNT(DISTINCT student.ID) AS total_enrolled
    FROM student
    JOIN takes ON student.ID = takes.ID
    WHERE student.dept_name = p_dept_name
      AND takes.semester = p_semester
      AND takes.takes_year = p_year;
END//

-- LOGIN

DROP PROCEDURE IF EXISTS login_user//

CREATE PROCEDURE login_user(
    IN p_username VARCHAR(40),
    IN p_password VARCHAR(100)
)
BEGIN
    SELECT users.user_id, users.role
    FROM users
    WHERE users.username = p_username
      AND users.password = SHA2(p_password, 256)
      AND (
            users.role = 'admin'
         OR (users.role = 'instructor' AND EXISTS (
                SELECT * FROM instructor i WHERE i.ID = users.user_id))
         OR (users.role = 'student' AND EXISTS (
                SELECT * FROM student st WHERE st.ID = users.user_id))
      );
END//



DROP PROCEDURE IF EXISTS update_instructor//

CREATE PROCEDURE update_instructor(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dept_name VARCHAR(20),
    IN p_salary DECIMAL(8,2),
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    UPDATE instructor
    SET first_name = p_first_name,
        middle_initial = p_middle_initial,
        last_name = p_last_name,
        dept_name = p_dept_name,
        salary = p_salary,
        instructor_dob_day = p_dob_day,
        instructor_dob_month = p_dob_month,
        instructor_dob_year = p_dob_year,
        phone_number = p_phone,
        email = p_email,
        street = p_street,
        city = p_city,
        state = p_state,
        zip = p_zip
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_student//

CREATE PROCEDURE update_student(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dept_name VARCHAR(20),
    IN p_tot_cred INT,
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    UPDATE student
    SET first_name = p_first_name,
        middle_initial = p_middle_initial,
        last_name = p_last_name,
        dept_name = p_dept_name,
        tot_cred = p_tot_cred,
        student_dob_day = p_dob_day,
        student_dob_month = p_dob_month,
        student_dob_year = p_dob_year,
        phone_number = p_phone,
        email = p_email,
        street = p_street,
        city = p_city,
        state = p_state,
        zip = p_zip
    WHERE ID = p_id;
END//

-- modify info (not ID)

DROP PROCEDURE IF EXISTS read_admin//

CREATE PROCEDURE read_admin(
    IN p_id VARCHAR(5)
)
BEGIN
    SELECT *
    FROM administrator
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_admin_personal//

CREATE PROCEDURE update_admin_personal(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    UPDATE administrator
    SET first_name = p_first_name,
        middle_initial = p_middle_initial,
        last_name = p_last_name,
        phone_number = p_phone,
        email = p_email,
        street = p_street,
        city = p_city,
        state = p_state,
        zip = p_zip
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_instructor_personal//

CREATE PROCEDURE update_instructor_personal(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    UPDATE instructor
    SET first_name = p_first_name,
        middle_initial = p_middle_initial,
        last_name = p_last_name,
        instructor_dob_day = p_dob_day,
        instructor_dob_month = p_dob_month,
        instructor_dob_year = p_dob_year,
        phone_number = p_phone,
        email = p_email,
        street = p_street,
        city = p_city,
        state = p_state,
        zip = p_zip
    WHERE ID = p_id;
END//

DROP PROCEDURE IF EXISTS update_student_personal//

CREATE PROCEDURE update_student_personal(
    IN p_id VARCHAR(5),
    IN p_first_name VARCHAR(20),
    IN p_middle_initial CHAR(1),
    IN p_last_name VARCHAR(20),
    IN p_dob_day INT,
    IN p_dob_month INT,
    IN p_dob_year INT,
    IN p_phone VARCHAR(12),
    IN p_email VARCHAR(40),
    IN p_street VARCHAR(20),
    IN p_city VARCHAR(20),
    IN p_state VARCHAR(20),
    IN p_zip VARCHAR(20)
)
BEGIN
    UPDATE student
    SET first_name = p_first_name,
        middle_initial = p_middle_initial,
        last_name = p_last_name,
        student_dob_day = p_dob_day,
        student_dob_month = p_dob_month,
        student_dob_year = p_dob_year,
        phone_number = p_phone,
        email = p_email,
        street = p_street,
        city = p_city,
        state = p_state,
        zip = p_zip
    WHERE ID = p_id;
END//

-- Check sections teaching based on the semester
DROP PROCEDURE IF EXISTS get_instructor_sections//

CREATE PROCEDURE get_instructor_sections(
    IN p_instructor_id VARCHAR(5),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT section.course_id,
           course.title,
           section.sec_id,
           section.semester,
           section.section_year AS year,
           section.building,
           section.room_number,
           section.time_slot_id,
           (SELECT COUNT(*) FROM takes
            WHERE takes.course_id = section.course_id AND takes.sec_id = section.sec_id
              AND takes.semester = section.semester AND takes.takes_year = section.section_year) AS enrolled
    FROM teaches
    JOIN section ON section.course_id = teaches.course_id
                  AND section.sec_id = teaches.sec_id
                  AND section.semester = teaches.semester
                  AND section.section_year = teaches.teaches_year
    JOIN course ON course.course_id = section.course_id
    WHERE teaches.ID = p_instructor_id
      AND section.semester = p_semester
      AND section.section_year = p_year
    ORDER BY section.course_id, section.sec_id;
END//

--  Check section roster
DROP PROCEDURE IF EXISTS get_section_roster//

CREATE PROCEDURE get_section_roster(
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT student.ID,
           student.first_name,
           student.last_name,
           student.email,
           takes.grade
    FROM takes
    JOIN student ON student.ID = takes.ID
    WHERE takes.course_id = p_course_id
      AND takes.sec_id = p_sec_id
      AND takes.semester = p_semester
      AND takes.takes_year = p_year
    ORDER BY student.last_name, student.first_name;
END//

--  Add students as advisor
DROP PROCEDURE IF EXISTS add_advisee//

CREATE PROCEDURE add_advisee(
    IN p_instructor_id VARCHAR(5),
    IN p_student_id VARCHAR(5)
)
BEGIN
    INSERT INTO advisor (s_ID, i_ID)
    VALUES (p_student_id, p_instructor_id)
    ON DUPLICATE KEY UPDATE i_ID = p_instructor_id;
END//

-- Remove students as advisor
DROP PROCEDURE IF EXISTS remove_advisee//

CREATE PROCEDURE remove_advisee(
    IN p_instructor_id VARCHAR(5),
    IN p_student_id VARCHAR(5)
)
BEGIN
    IF NOT EXISTS (
        SELECT * FROM advisor
        WHERE s_ID = p_student_id AND i_ID = p_instructor_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Student is not advised by this instructor';
    ELSE
        DELETE FROM advisor
        WHERE s_ID = p_student_id AND i_ID = p_instructor_id;
    END IF;
END//

--  list of this instructor's advisees
DROP PROCEDURE IF EXISTS get_instructor_advisees//

CREATE PROCEDURE get_instructor_advisees(
    IN p_instructor_id VARCHAR(5)
)
BEGIN
    SELECT student.ID,
           student.first_name,
           student.last_name,
           student.dept_name,
           student.tot_cred,
           student.email
    FROM advisor
    JOIN student ON student.ID = advisor.s_ID
    WHERE advisor.i_ID = p_instructor_id
    ORDER BY student.last_name, student.first_name;
END//

-- Add students as advisor
DROP PROCEDURE IF EXISTS get_students_without_advisor//

CREATE PROCEDURE get_students_without_advisor()
BEGIN
    SELECT student.ID,
           student.first_name,
           student.last_name
    FROM student 
    ORDER BY student.last_name, student.first_name;
END//

-- Modify course prerequisites 
DROP PROCEDURE IF EXISTS add_prerequisite//

CREATE PROCEDURE add_prerequisite(
    IN p_course_id VARCHAR(8),
    IN p_prereq_id VARCHAR(8)
)
BEGIN
    INSERT INTO prereq (course_id, prereq_id)
    VALUES (p_course_id, p_prereq_id);
END//

-- Modify course prerequisites
DROP PROCEDURE IF EXISTS remove_prerequisite//

CREATE PROCEDURE remove_prerequisite(
    IN p_course_id VARCHAR(8),
    IN p_prereq_id VARCHAR(8)
)
BEGIN
    DELETE FROM prereq
    WHERE course_id = p_course_id
      AND prereq_id = p_prereq_id;
END//

-- list prereq
DROP PROCEDURE IF EXISTS read_prerequisites//

CREATE PROCEDURE read_prerequisites(
    IN p_course_id VARCHAR(8)
)
BEGIN
    SELECT prereq.course_id,
           course.title,
           prereq.prereq_id,
           (SELECT course.title
                FROM course
                WHERE course.course_id = prereq.prereq_id) AS prereq_title
    FROM prereq
    JOIN course ON course.course_id = prereq.course_id
    WHERE p_course_id IS NULL OR prereq.course_id = p_course_id
    ORDER BY prereq.course_id, prereq.prereq_id;
END//

-- Check courses based on the semester,status

DROP PROCEDURE IF EXISTS get_student_courses//

CREATE PROCEDURE get_student_courses(
    IN p_student_id VARCHAR(5),
    IN p_semester VARCHAR(6),
    IN p_year INT
)
BEGIN
    SELECT takes.course_id,
           course.title,
           takes.sec_id,
           takes.semester,
           takes.takes_year AS year,
           course.credits,
           takes.grade,
           CASE WHEN takes.grade IS NULL THEN 'In progress' ELSE 'Completed' END AS status
    FROM takes
    JOIN course ON course.course_id = takes.course_id
    WHERE takes.ID = p_student_id
      AND (p_semester IS NULL OR takes.semester = p_semester)
      AND (p_year IS NULL OR takes.takes_year = p_year)
    ORDER BY takes.takes_year, takes.semester, takes.course_id;
END//

-- Check for section's information 

DROP PROCEDURE IF EXISTS get_sections_info//

CREATE PROCEDURE get_sections_info(
    IN p_semester VARCHAR(6),
    IN p_year INT,
    IN p_student_id VARCHAR(5)
)
BEGIN
    SELECT section.course_id,
           course.title,
           section.sec_id,
           section.semester,
           section.section_year AS year,
           course.credits,
           course.dept_name,
           instructor.first_name AS instructor_first_name,
           instructor.last_name AS instructor_last_name,
           section.building,
           section.room_number,
           classroom.capacity,
           section.time_slot_id,
           EXISTS (SELECT * FROM takes
                   WHERE takes.ID = p_student_id
                     AND takes.course_id = section.course_id AND takes.sec_id = section.sec_id
                     AND takes.semester = section.semester AND takes.takes_year = section.section_year) AS registered
    FROM section
    JOIN course ON course.course_id = section.course_id
    LEFT JOIN classroom ON classroom.building = section.building AND classroom.room_number = section.room_number
    LEFT JOIN teaches ON teaches.course_id = section.course_id AND teaches.sec_id = section.sec_id
                        AND teaches.semester = section.semester AND teaches.teaches_year = section.section_year
    LEFT JOIN instructor ON instructor.ID = teaches.ID
    WHERE section.semester = p_semester
      AND section.section_year = p_year
    ORDER BY section.course_id, section.sec_id;
END//

-- Check for advisor's information
DROP PROCEDURE IF EXISTS get_student_advisor//

CREATE PROCEDURE get_student_advisor(
    IN p_student_id VARCHAR(5)
)
BEGIN
    SELECT instructor.first_name,
           instructor.last_name,
           instructor.dept_name,
           instructor.email,
           instructor.phone_number
    FROM advisor
    JOIN instructor ON instructor.ID = advisor.i_ID
    WHERE advisor.s_ID = p_student_id;
END//



DELIMITER ;