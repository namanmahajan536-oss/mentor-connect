-- Online Mentor Connect and Career Guidance System
-- Source: DBMS Phase 3 PDF, Section 7 (MySQL 8.0)

CREATE DATABASE IF NOT EXISTS Mentor_Connect;
USE Mentor_Connect;
CREATE TABLE Department (
Department_ID INT PRIMARY KEY, Department_Name VARCHAR(100) NOT NULL,
Department_Code VARCHAR(20) NOT NULL UNIQUE, Contact_Email VARCHAR(254),
Office_Location VARCHAR(120));
CREATE TABLE Student (
Student_ID BIGINT PRIMARY KEY, First_Name VARCHAR(60) NOT NULL, Last_Name VARCHAR(60) NOT NULL,
Email VARCHAR(254) NOT NULL UNIQUE, Phone VARCHAR(20), Date_of_Birth DATE,
Department_ID INT NOT NULL, Year_of_Study SMALLINT, Career_Interest VARCHAR(200),
Student_Status VARCHAR(20) NOT NULL CHECK (Student_Status IN ('Active','Graduated','Suspended','Inactive')),
FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID));
CREATE TABLE Mentor (
Mentor_ID BIGINT PRIMARY KEY, First_Name VARCHAR(60) NOT NULL, Last_Name VARCHAR(60) NOT NULL,
Email VARCHAR(254) NOT NULL UNIQUE, Phone VARCHAR(20), Current_Organization VARCHAR(150),
Job_Title VARCHAR(100), Experience_Years DECIMAL(4,1) CHECK (Experience_Years >= 0),
Bio TEXT, Mentor_Status VARCHAR(20) NOT NULL CHECK (Mentor_Status IN ('Available','Busy','On_Leave','Inactive')));
CREATE TABLE Skill (
Skill_ID INT PRIMARY KEY, Skill_Name VARCHAR(100) NOT NULL UNIQUE,
Skill_Category VARCHAR(80), Skill_Description TEXT);
CREATE TABLE Student_Skill (
StudentSkill_ID BIGINT PRIMARY KEY, Student_ID BIGINT NOT NULL, Skill_ID INT NOT NULL,
Proficiency_Level VARCHAR(20) NOT NULL CHECK (Proficiency_Level IN ('Beginner','Intermediate','Advanced','Expert')),
Interest_Level SMALLINT CHECK (Interest_Level BETWEEN 1 AND 5), Added_Date DATE,
UNIQUE(Student_ID,Skill_ID), FOREIGN KEY(Student_ID) REFERENCES Student(Student_ID),
FOREIGN KEY(Skill_ID) REFERENCES Skill(Skill_ID));
CREATE TABLE Mentor_Skill (
MentorSkill_ID BIGINT PRIMARY KEY, Mentor_ID BIGINT NOT NULL, Skill_ID INT NOT NULL,
Proficiency_Level VARCHAR(20) NOT NULL CHECK (Proficiency_Level IN ('Beginner','Intermediate','Advanced','Expert')),
Years_of_Experience DECIMAL(4,1) CHECK (Years_of_Experience >= 0), Added_Date DATE,
UNIQUE(Mentor_ID,Skill_ID), FOREIGN KEY(Mentor_ID) REFERENCES Mentor(Mentor_ID),
FOREIGN KEY(Skill_ID) REFERENCES Skill(Skill_ID));
CREATE TABLE Mentoring_Request (
Request_ID BIGINT PRIMARY KEY, Student_ID BIGINT NOT NULL, Mentor_ID BIGINT NOT NULL,
Request_Date TIMESTAMP NOT NULL, Request_Message TEXT,
Request_Status VARCHAR(20) NOT NULL CHECK (Request_Status IN ('Pending','Accepted','Rejected','Cancelled','Completed')),
Response_Date TIMESTAMP, Priority_Level VARCHAR(15) CHECK (Priority_Level IN ('Low','Normal','High','Urgent')),
FOREIGN KEY(Student_ID) REFERENCES Student(Student_ID), FOREIGN KEY(Mentor_ID) REFERENCES Mentor(Mentor_ID));
CREATE TABLE Mentoring_Session (
Session_ID BIGINT PRIMARY KEY, Request_ID BIGINT NOT NULL UNIQUE, Student_ID BIGINT NOT NULL,
Mentor_ID BIGINT NOT NULL, Session_Title VARCHAR(150) NOT NULL, Session_Date DATE NOT NULL,
Start_Time TIME NOT NULL, End_Time TIME NOT NULL, Session_Type VARCHAR(30),
Session_Status VARCHAR(20) NOT NULL CHECK (Session_Status IN ('Scheduled','In_Progress','Completed','Cancelled')),
Session_Notes TEXT, CHECK(End_Time > Start_Time),
FOREIGN KEY(Request_ID) REFERENCES Mentoring_Request(Request_ID),
FOREIGN KEY(Student_ID) REFERENCES Student(Student_ID), FOREIGN KEY(Mentor_ID) REFERENCES Mentor(Mentor_ID));
CREATE TABLE Appointment (
Appointment_ID BIGINT PRIMARY KEY, Session_ID BIGINT NOT NULL UNIQUE, Booking_Date TIMESTAMP NOT NULL,
Appointment_Status VARCHAR(20) NOT NULL CHECK (Appointment_Status IN ('Scheduled','Confirmed','Completed','Cancelled','No_Show')),
Meeting_Mode VARCHAR(10) NOT NULL CHECK (Meeting_Mode IN ('Online','Offline','Hybrid')), Meeting_Link TEXT,
FOREIGN KEY(Session_ID) REFERENCES Mentoring_Session(Session_ID));
CREATE TABLE Resource (
Resource_ID BIGINT PRIMARY KEY, Mentor_ID BIGINT NOT NULL, Resource_Title VARCHAR(200) NOT NULL,
Resource_Type VARCHAR(20) NOT NULL CHECK (Resource_Type IN ('Article','Video','Document','Course','Link')),
Description TEXT, Upload_Date DATE NOT NULL, Resource_Link TEXT NOT NULL, Resource_Status VARCHAR(20),
FOREIGN KEY(Mentor_ID) REFERENCES Mentor(Mentor_ID));
CREATE TABLE Student_Resource (
Student_ID BIGINT NOT NULL, Resource_ID BIGINT NOT NULL, Access_Date TIMESTAMP,
PRIMARY KEY(Student_ID,Resource_ID), FOREIGN KEY(Student_ID) REFERENCES Student(Student_ID),
FOREIGN KEY(Resource_ID) REFERENCES Resource(Resource_ID));
CREATE TABLE Feedback (
Feedback_ID BIGINT PRIMARY KEY, Student_ID BIGINT NOT NULL, Mentor_ID BIGINT NOT NULL,
Session_ID BIGINT NOT NULL, Rating SMALLINT NOT NULL CHECK(Rating BETWEEN 1 AND 5),
Comment TEXT, Feedback_Date TIMESTAMP NOT NULL, Feedback_Type VARCHAR(30), UNIQUE(Student_ID,Session_ID),
FOREIGN KEY(Student_ID) REFERENCES Student(Student_ID), FOREIGN KEY(Mentor_ID) REFERENCES Mentor(Mentor_ID),
FOREIGN KEY(Session_ID) REFERENCES Mentoring_Session(Session_ID));
CREATE TABLE Message (
Message_ID BIGINT PRIMARY KEY, Message_Content TEXT NOT NULL, Sent_Time TIMESTAMP NOT NULL,
Message_Status VARCHAR(20), Attachment_Reference TEXT, Sender_Student_ID BIGINT, Sender_Mentor_ID BIGINT,
Recipient_Student_ID BIGINT, Recipient_Mentor_ID BIGINT,
CHECK((Sender_Student_ID IS NOT NULL AND Sender_Mentor_ID IS NULL) OR (Sender_Student_ID IS NULL AND Sender_Mentor_ID IS NOT NULL)),
CHECK((Recipient_Student_ID IS NOT NULL AND Recipient_Mentor_ID IS NULL) OR (Recipient_Student_ID IS NULL AND Recipient_Mentor_ID IS NOT NULL)),
FOREIGN KEY(Sender_Student_ID) REFERENCES Student(Student_ID), FOREIGN KEY(Sender_Mentor_ID) REFERENCES Mentor(Mentor_ID),
FOREIGN KEY(Recipient_Student_ID) REFERENCES Student(Student_ID), FOREIGN KEY(Recipient_Mentor_ID) REFERENCES Mentor(Mentor_ID));

DBMS Phase 3 • Online Mentor Connect

Page 6
