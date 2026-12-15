-- Fictional demonstration data and JOIN queries from DBMS Phase 3.
-- Run after 01_schema.sql. Run these INSERT statements once on a fresh database.

USE Mentor_Connect;

INSERT INTO Department VALUES (1,'Computer Science','CSE','cse@college.edu','Block A');
INSERT INTO Student VALUES
(1001,'Aarav','Sharma','aarav@college.edu','9876500001','2005-04-10',1,2,'Data Science','Active'),
(1002,'Riya','Verma','riya@college.edu','9876500002','2006-02-14',1,1,'Web Development','Active');
INSERT INTO Mentor VALUES
(2001,'Neha','Kapoor','neha@college.edu','9876500010','TechNova','Software Engineer',5.0,'Backend mentor','Available');
INSERT INTO Skill VALUES
(10,'Python','Programming','Python programming language'),
(11,'SQL','Database','Relational database querying');
INSERT INTO Student_Skill VALUES
(3001,1001,10,'Intermediate',4,'2026-09-01'),
(3002,1002,11,'Beginner',5,'2026-09-02');
INSERT INTO Mentor_Skill VALUES
(4001,2001,10,'Expert',5.0,'2026-08-01'),
(4002,2001,11,'Advanced',4.0,'2026-08-01');
INSERT INTO Mentoring_Request VALUES
(5001,1001,2001,'2026-10-01 10:00:00','Need help with Python','Accepted','2026-10-01 12:00:00','High');
INSERT INTO Mentoring_Session VALUES
(6001,5001,1001,2001,'Python Career Guidance','2026-10-05','10:00:00','11:00:00','Online','Completed','Discussed roadmap');
INSERT INTO Appointment VALUES
(7001,6001,'2026-10-02 09:00:00','Completed','Online','https://meet.example/session');
INSERT INTO Resource VALUES
(8001,2001,'Python Roadmap','Document','Beginner to advanced roadmap','2026-10-03','https://example.com/python','Active');
INSERT INTO Student_Resource VALUES (1001,8001,'2026-10-04 15:00:00');
INSERT INTO Feedback VALUES
(9001,1001,2001,6001,5,'Very useful session','2026-10-05 11:05:00','Session');
INSERT INTO Message VALUES
(9101,'Thank you for the guidance','2026-10-05 11:10:00','Read',NULL,1001,NULL,NULL,2001);

-- Query 1: Student, department, and skills
SELECT s.Student_ID, s.First_Name, d.Department_Name, sk.Skill_Name, ss.Proficiency_Level
FROM Student s
JOIN Department d ON s.Department_ID=d.Department_ID
JOIN Student_Skill ss ON s.Student_ID=ss.Student_ID
JOIN Skill sk ON ss.Skill_ID=sk.Skill_ID
ORDER BY s.Student_ID;

-- Query 2: Mentoring request and session
SELECT r.Request_ID, st.First_Name AS Student, m.First_Name AS Mentor,
       r.Request_Status, se.Session_Title, se.Session_Status
FROM Mentoring_Request r
JOIN Student st ON r.Student_ID=st.Student_ID
JOIN Mentor m ON r.Mentor_ID=m.Mentor_ID
LEFT JOIN Mentoring_Session se ON r.Request_ID=se.Request_ID;

-- Query 3: Resources accessed by students
SELECT re.Resource_Title, m.First_Name AS Mentor, s.First_Name AS Student, sr.Access_Date
FROM Student_Resource sr
JOIN Student s ON sr.Student_ID= s.Student_ID
JOIN Resource re ON sr.Resource_ID=re.Resource_ID
JOIN Mentor m ON re.Mentor_ID=m.Mentor_ID;
