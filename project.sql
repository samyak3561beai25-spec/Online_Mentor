
-- =====================================================
-- ONLINE MENTOR CONNECT AND CAREER GUIDANCE SYSTEM
-- COMPLETE DBMS PROJECT
-- =====================================================

CREATE DATABASE IF NOT EXISTS Mentor_Connect;
USE Mentor_Connect;

-- =====================================================
-- 1. DEPARTMENT TABLE
-- =====================================================

CREATE TABLE Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL,
    Department_Code VARCHAR(20) UNIQUE NOT NULL,
    Contact_Email VARCHAR(254),
    Office_Location VARCHAR(120)
);

-- =====================================================
-- 2. STUDENT TABLE
-- =====================================================

CREATE TABLE Student (
    Student_ID BIGINT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) UNIQUE NOT NULL,
    Phone VARCHAR(20),
    Date_of_Birth DATE,
    Department_ID INT NOT NULL,
    Year_of_Study SMALLINT,
    Career_Interest VARCHAR(200),
    Student_Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (Department_ID)
        REFERENCES Department(Department_ID),
    CHECK (Student_Status IN
        ('Active','Graduated','Suspended','Inactive'))
);

-- =====================================================
-- 3. MENTOR TABLE
-- =====================================================

CREATE TABLE Mentor (
    Mentor_ID BIGINT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) UNIQUE NOT NULL,
    Phone VARCHAR(20),
    Current_Organization VARCHAR(150),
    Job_Title VARCHAR(100),
    Experience_Years DECIMAL(4,1),
    Bio TEXT,
    Mentor_Status VARCHAR(20) NOT NULL,
    CHECK (Experience_Years >= 0),
    CHECK (Mentor_Status IN
        ('Available','Busy','On_Leave','Inactive'))
);

-- =====================================================
-- 4. SKILL TABLE
-- =====================================================

CREATE TABLE Skill (
    Skill_ID INT PRIMARY KEY,
    Skill_Name VARCHAR(100) UNIQUE NOT NULL,
    Skill_Category VARCHAR(80),
    Skill_Description TEXT
);

-- =====================================================
-- 5. STUDENT SKILL TABLE
-- =====================================================

CREATE TABLE Student_Skill (
    StudentSkill_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level VARCHAR(20) NOT NULL,
    Interest_Level SMALLINT,
    Added_Date DATE,
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID),
    UNIQUE (Student_ID, Skill_ID),
    CHECK (Proficiency_Level IN
        ('Beginner','Intermediate','Advanced','Expert')),
    CHECK (Interest_Level BETWEEN 1 AND 5)
);

-- =====================================================
-- 6. MENTOR SKILL TABLE
-- =====================================================

CREATE TABLE Mentor_Skill (
    MentorSkill_ID BIGINT PRIMARY KEY,
    Mentor_ID BIGINT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level VARCHAR(20) NOT NULL,
    Years_of_Experience DECIMAL(4,1),
    Added_Date DATE,
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID),
    UNIQUE (Mentor_ID, Skill_ID),
    CHECK (Proficiency_Level IN
        ('Beginner','Intermediate','Advanced','Expert')),
    CHECK (Years_of_Experience >= 0)
);

-- =====================================================
-- 7. MENTORING REQUEST TABLE
-- =====================================================

CREATE TABLE Mentoring_Request (
    Request_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Request_Date TIMESTAMP NOT NULL,
    Request_Message TEXT,
    Request_Status VARCHAR(20) NOT NULL,
    Response_Date TIMESTAMP,
    Priority_Level VARCHAR(15),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    CHECK (Request_Status IN
        ('Pending','Accepted','Rejected','Cancelled','Completed')),
    CHECK (Priority_Level IN ('Low','Normal','High','Urgent'))
);

-- =====================================================
-- 8. MENTORING SESSION TABLE
-- =====================================================

CREATE TABLE Mentoring_Session (
    Session_ID BIGINT PRIMARY KEY,
    Request_ID BIGINT NOT NULL UNIQUE,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Session_Title VARCHAR(150) NOT NULL,
    Session_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Session_Type VARCHAR(30),
    Session_Status VARCHAR(20) NOT NULL,
    Session_Notes TEXT,
    FOREIGN KEY (Request_ID) REFERENCES Mentoring_Request(Request_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    CHECK (End_Time > Start_Time),
    CHECK (Session_Status IN
        ('Scheduled','In_Progress','Completed','Cancelled'))
);

-- =====================================================
-- 9. APPOINTMENT TABLE
-- =====================================================

CREATE TABLE Appointment (
    Appointment_ID BIGINT PRIMARY KEY,
    Session_ID BIGINT NOT NULL UNIQUE,
    Booking_Date TIMESTAMP NOT NULL,
    Appointment_Status VARCHAR(20) NOT NULL,
    Meeting_Mode VARCHAR(10) NOT NULL,
    Meeting_Link TEXT,
    FOREIGN KEY (Session_ID) REFERENCES Mentoring_Session(Session_ID),
    CHECK (Appointment_Status IN
        ('Scheduled','Confirmed','Completed','Cancelled','No_Show')),
    CHECK (Meeting_Mode IN ('Online','Offline','Hybrid'))
);

-- =====================================================
-- 10. RESOURCE TABLE
-- =====================================================

CREATE TABLE Resource (
    Resource_ID BIGINT PRIMARY KEY,
    Mentor_ID BIGINT NOT NULL,
    Resource_Title VARCHAR(200) NOT NULL,
    Resource_Type VARCHAR(20) NOT NULL,
    Description TEXT,
    Upload_Date DATE NOT NULL,
    Resource_Link TEXT NOT NULL,
    Resource_Status VARCHAR(20),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    CHECK (Resource_Type IN
        ('Article','Video','Document','Course','Link'))
);

-- =====================================================
-- 11. STUDENT RESOURCE TABLE
-- =====================================================

CREATE TABLE Student_Resource (
    Student_ID BIGINT,
    Resource_ID BIGINT,
    Access_Date TIMESTAMP,
    PRIMARY KEY (Student_ID, Resource_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Resource_ID) REFERENCES Resource(Resource_ID)
);

-- =====================================================
-- 12. FEEDBACK TABLE
-- =====================================================

CREATE TABLE Feedback (
    Feedback_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Session_ID BIGINT NOT NULL,
    Rating SMALLINT NOT NULL,
    Comment TEXT,
    Feedback_Date TIMESTAMP NOT NULL,
    Feedback_Type VARCHAR(30),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Session_ID) REFERENCES Mentoring_Session(Session_ID),
    UNIQUE (Student_ID, Session_ID),
    CHECK (Rating BETWEEN 1 AND 5)
);

-- =====================================================
-- 13. MESSAGE TABLE
-- =====================================================

CREATE TABLE Message (
    Message_ID BIGINT PRIMARY KEY,
    Message_Content TEXT NOT NULL,
    Sent_Time TIMESTAMP NOT NULL,
    Message_Status VARCHAR(20),
    Attachment_Reference TEXT,
    Sender_Student_ID BIGINT,
    Sender_Mentor_ID BIGINT,
    Recipient_Student_ID BIGINT,
    Recipient_Mentor_ID BIGINT,
    FOREIGN KEY (Sender_Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Sender_Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Recipient_Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Recipient_Mentor_ID) REFERENCES Mentor(Mentor_ID),
    CHECK (
        (Sender_Student_ID IS NOT NULL AND Sender_Mentor_ID IS NULL)
        OR
        (Sender_Student_ID IS NULL AND Sender_Mentor_ID IS NOT NULL)
    ),
    CHECK (
        (Recipient_Student_ID IS NOT NULL AND Recipient_Mentor_ID IS NULL)
        OR
        (Recipient_Student_ID IS NULL AND Recipient_Mentor_ID IS NOT NULL)
    )
);

-- =====================================================
-- SAMPLE DATA
-- =====================================================

INSERT INTO Department VALUES
(1,'Computer Science','CSE','cse@college.edu','Block A'),
(2,'Electronics','ECE','ece@college.edu','Block B');

INSERT INTO Student VALUES
(1001,'Aarav','Sharma','aarav@gmail.com','9876543210',
 '2005-05-10',1,2,'Artificial Intelligence','Active'),
(1002,'Riya','Verma','riya@gmail.com','9876543211',
 '2005-08-15',1,2,'Web Development','Active');

INSERT INTO Mentor VALUES
(2001,'Neha','Kapoor','neha@gmail.com','9876543212',
 'Google','Software Engineer',7.0,'AI Expert','Available'),
(2002,'Rahul','Mehta','rahulmentor@gmail.com','9876543213',
 'Microsoft','Developer',5.0,'Web Developer','Available');

INSERT INTO Skill VALUES
(1,'Python','Programming','Python programming'),
(2,'Java','Programming','Java programming'),
(3,'Machine Learning','AI','ML concepts'),
(4,'Web Development','Development','Frontend and backend');

INSERT INTO Student_Skill VALUES
(3001,1001,1,'Intermediate',5,CURDATE()),
(3002,1002,4,'Beginner',4,CURDATE());

INSERT INTO Mentor_Skill VALUES
(4001,2001,1,'Expert',7,CURDATE()),
(4002,2001,3,'Advanced',5,CURDATE()),
(4003,2002,4,'Expert',5,CURDATE());

INSERT INTO Mentoring_Request VALUES
(5001,1001,2001,NOW(),'Need career guidance',
 'Accepted',NOW(),'High'),
(5002,1002,2002,NOW(),'Need web development guidance',
 'Pending',NULL,'Normal');

INSERT INTO Mentoring_Session VALUES
(6001,5001,1001,2001,'AI Career Guidance',
 CURDATE(),'10:00:00','11:00:00',
 'Online','Completed','Career guidance session');

INSERT INTO Appointment VALUES
(7001,6001,NOW(),'Completed','Online','https://meet.example.com/1');

INSERT INTO Resource VALUES
(8001,2001,'Python Learning Guide','Document',
 'Python learning material',CURDATE(),
 'https://example.com/python','Active');

INSERT INTO Student_Resource VALUES
(1001,8001,NOW());

INSERT INTO Feedback VALUES
(9001,1001,2001,6001,5,
 'Excellent guidance',NOW(),'Session');

INSERT INTO Message VALUES
(10001,'Thank you for the guidance',NOW(),'Sent',NULL,
 1001,NULL,NULL,2001);

-- =====================================================
-- FEEDBACK AUDIT TABLE
-- =====================================================

CREATE TABLE Feedback_Audit (
    Audit_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
    Feedback_ID BIGINT NOT NULL,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Rating SMALLINT NOT NULL,
    Audit_Time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- CURSOR PROCEDURE 1: PENDING REQUEST REPORT
-- =====================================================

DELIMITER $$

CREATE PROCEDURE sp_cursor_pending_request_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_id BIGINT;
    DECLARE v_student BIGINT;
    DECLARE v_mentor BIGINT;
    DECLARE v_date TIMESTAMP;
    DECLARE v_status VARCHAR(20);

    DECLARE cur CURSOR FOR
        SELECT Request_ID, Student_ID, Mentor_ID,
               Request_Date, Request_Status
        FROM Mentoring_Request
        ORDER BY Request_Date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_request_report;

    CREATE TEMPORARY TABLE tmp_request_report (
        Request_ID BIGINT,
        Student_ID BIGINT,
        Mentor_ID BIGINT,
        Request_Date TIMESTAMP,
        Request_Status VARCHAR(20)
    );

    OPEN cur;

    request_loop: LOOP
        FETCH cur INTO v_id,v_student,v_mentor,v_date,v_status;

        IF v_done THEN
            LEAVE request_loop;
        END IF;

        INSERT INTO tmp_request_report
        VALUES(v_id,v_student,v_mentor,v_date,v_status);
    END LOOP;

    CLOSE cur;

    SELECT r.Request_ID,
           s.First_Name AS Student_Name,
           m.First_Name AS Mentor_Name,
           r.Request_Status
    FROM tmp_request_report r
    JOIN Student s ON r.Student_ID=s.Student_ID
    JOIN Mentor m ON r.Mentor_ID=m.Mentor_ID;

    DROP TEMPORARY TABLE tmp_request_report;
END$$

-- =====================================================
-- CURSOR PROCEDURE 2: MENTOR WORKLOAD REPORT
-- =====================================================

CREATE PROCEDURE sp_cursor_mentor_workload_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_id BIGINT;
    DECLARE v_name VARCHAR(130);
    DECLARE v_total INT;
    DECLARE v_completed INT;
    DECLARE v_scheduled INT;

    DECLARE cur CURSOR FOR
        SELECT m.Mentor_ID,
               CONCAT(m.First_Name,' ',m.Last_Name),
               COUNT(se.Session_ID),
               SUM(CASE WHEN se.Session_Status='Completed'
                   THEN 1 ELSE 0 END),
               SUM(CASE WHEN se.Session_Status='Scheduled'
                   THEN 1 ELSE 0 END)
        FROM Mentor m
        LEFT JOIN Mentoring_Session se
        ON m.Mentor_ID=se.Mentor_ID
        GROUP BY m.Mentor_ID,m.First_Name,m.Last_Name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done=TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_workload;

    CREATE TEMPORARY TABLE tmp_workload(
        Mentor_ID BIGINT,
        Mentor_Name VARCHAR(130),
        Total_Sessions INT,
        Completed INT,
        Scheduled INT
    );

    OPEN cur;

    workload_loop: LOOP
        FETCH cur INTO v_id,v_name,v_total,v_completed,v_scheduled;

        IF v_done THEN
            LEAVE workload_loop;
        END IF;

        INSERT INTO tmp_workload
        VALUES(v_id,v_name,v_total,v_completed,v_scheduled);
    END LOOP;

    CLOSE cur;

    SELECT * FROM tmp_workload
    ORDER BY Total_Sessions DESC;

    DROP TEMPORARY TABLE tmp_workload;
END$$

-- =====================================================
-- PROCEDURE 1: SUBMIT MENTORING REQUEST
-- =====================================================

CREATE PROCEDURE sp_submit_mentoring_request(
    IN p_request_id BIGINT,
    IN p_student_id BIGINT,
    IN p_mentor_id BIGINT,
    IN p_message TEXT,
    IN p_priority VARCHAR(15),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_student_status VARCHAR(20);
    DECLARE v_mentor_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result='Request failed';
        RESIGNAL;
    END;

    IF p_request_id IS NULL OR p_student_id IS NULL
       OR p_mentor_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='IDs are required';
    END IF;

    IF p_priority NOT IN ('Low','Normal','High','Urgent')
       OR p_priority IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid priority';
    END IF;

    START TRANSACTION;

    SELECT Student_Status INTO v_student_status
    FROM Student WHERE Student_ID=p_student_id;

    SELECT Mentor_Status INTO v_mentor_status
    FROM Mentor WHERE Mentor_ID=p_mentor_id;

    IF v_student_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Student is not active';
    END IF;

    IF v_mentor_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Mentor is not available';
    END IF;

    INSERT INTO Mentoring_Request
    VALUES(p_request_id,p_student_id,p_mentor_id,NOW(),
           p_message,'Pending',NULL,p_priority);

    COMMIT;
    SET p_result='Request submitted successfully';
END$$

-- =====================================================
-- PROCEDURE 2: RESPOND TO REQUEST
-- =====================================================

CREATE PROCEDURE sp_respond_to_request(
    IN p_request_id BIGINT,
    IN p_new_status VARCHAR(20),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_rows INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result='Response failed';
        RESIGNAL;
    END;

    IF p_new_status NOT IN ('Accepted','Rejected','Cancelled')
       OR p_new_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid request status';
    END IF;

    START TRANSACTION;

    UPDATE Mentoring_Request
    SET Request_Status=p_new_status,
        Response_Date=NOW()
    WHERE Request_ID=p_request_id
      AND Request_Status='Pending';

    SET v_rows=ROW_COUNT();

    IF v_rows=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Request not found or not pending';
    END IF;

    COMMIT;
    SET p_result='Response saved successfully';
END$$

-- =====================================================
-- FUNCTION 1: MENTOR AVERAGE RATING
-- =====================================================

CREATE FUNCTION fn_mentor_average_rating(p_mentor_id BIGINT)
RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
    DECLARE v_average DECIMAL(4,2) DEFAULT 0;

    IF p_mentor_id IS NULL OR p_mentor_id<=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid Mentor ID';
    END IF;

    SELECT IFNULL(ROUND(AVG(Rating),2),0)
    INTO v_average
    FROM Feedback
    WHERE Mentor_ID=p_mentor_id;

    RETURN v_average;
END$$

-- =====================================================
-- FUNCTION 2: STUDENT COMPLETED SESSIONS
-- =====================================================

CREATE FUNCTION fn_student_completed_sessions(p_student_id BIGINT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    IF p_student_id IS NULL OR p_student_id<=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid Student ID';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Mentoring_Session
    WHERE Student_ID=p_student_id
      AND Session_Status='Completed';

    RETURN v_count;
END$$

-- =====================================================
-- TRIGGER 1: VALIDATE FEEDBACK
-- =====================================================

CREATE TRIGGER trg_feedback_before_insert
BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_status VARCHAR(20);

    IF NEW.Rating IS NULL OR NEW.Rating<1 OR NEW.Rating>5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Rating must be between 1 and 5';
    END IF;

    SELECT COUNT(*), IFNULL(MAX(Session_Status),'')
    INTO v_count,v_status
    FROM Mentoring_Session
    WHERE Session_ID=NEW.Session_ID
      AND Student_ID=NEW.Student_ID
      AND Mentor_ID=NEW.Mentor_ID;

    IF v_count=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Feedback participants do not match session';
    END IF;

    IF v_status<>'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Session must be completed first';
    END IF;
END$$

-- =====================================================
-- TRIGGER 2: FEEDBACK AUDIT
-- =====================================================

CREATE TRIGGER trg_feedback_after_insert_audit
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN
    INSERT INTO Feedback_Audit
    (Feedback_ID,Student_ID,Mentor_ID,Rating,Audit_Time)
    VALUES
    (NEW.Feedback_ID,NEW.Student_ID,NEW.Mentor_ID,
     NEW.Rating,NOW());
END$$

DELIMITER ;

-- =====================================================
-- VIEWS
-- =====================================================

CREATE VIEW Mentor_Rating_View AS
SELECT m.Mentor_ID,
       m.First_Name,
       m.Last_Name,
       m.Job_Title,
       IFNULL(AVG(f.Rating),0) AS Average_Rating
FROM Mentor m
LEFT JOIN Feedback f
ON m.Mentor_ID=f.Mentor_ID
GROUP BY m.Mentor_ID,m.First_Name,m.Last_Name,m.Job_Title;

CREATE VIEW Pending_Requests AS
SELECT *
FROM Mentoring_Request
WHERE Request_Status='Pending';

-- =====================================================
-- FINAL PROJECT REPORT QUERIES
-- =====================================================

-- All students
SELECT * FROM Student;

-- All mentors
SELECT * FROM Mentor;

-- Student and department details
SELECT s.First_Name,s.Last_Name,d.Department_Name
FROM Student s
JOIN Department d
ON s.Department_ID=d.Department_ID;

-- Mentoring requests with names
SELECT r.Request_ID,
       s.First_Name AS Student,
       m.First_Name AS Mentor,
       r.Request_Status
FROM Mentoring_Request r
JOIN Student s ON r.Student_ID=s.Student_ID
JOIN Mentor m ON r.Mentor_ID=m.Mentor_ID;

-- Mentor skills
SELECT m.First_Name,sk.Skill_Name,ms.Proficiency_Level
FROM Mentor m
JOIN Mentor_Skill ms ON m.Mentor_ID=ms.Mentor_ID
JOIN Skill sk ON ms.Skill_ID=sk.Skill_ID;

-- Average mentor ratings
SELECT * FROM Mentor_Rating_View;

-- Completed sessions per student
SELECT Student_ID,COUNT(*) AS Completed_Sessions
FROM Mentoring_Session
WHERE Session_Status='Completed'
GROUP BY Student_ID;

-- Feedback audit
SELECT * FROM Feedback_Audit;

-- Run cursor reports
CALL sp_cursor_pending_request_report();
CALL sp_cursor_mentor_workload_report();

-- Run functions
SELECT fn_mentor_average_rating(2001);
SELECT fn_student_completed_sessions(1001);

-- Show triggers
SHOW TRIGGERS;

-- Show all tables
SHOW TABLES;
