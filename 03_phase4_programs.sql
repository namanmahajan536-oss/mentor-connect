-- Phase 4: MySQL cursors, procedures, functions and triggers.
-- Requires 01_schema.sql and 02_sample_data_and_queries.sql first.
-- Run in MySQL Workbench with MySQL 8.0.

USE Mentor_Connect;
DELIMITER $$
CREATE PROCEDURE sp_cursor_pending_request_report()
BEGIN
DECLARE v_done BOOLEAN DEFAULT FALSE;
DECLARE v_request_id BIGINT;
DECLARE v_student_id BIGINT;
DECLARE v_mentor_id BIGINT;
DECLARE v_request_date TIMESTAMP;
DECLARE v_status VARCHAR(20);
DECLARE cur_requests CURSOR FOR
SELECT Request_ID, Student_ID, Mentor_ID, Request_Date, Request_Status
FROM Mentoring_Request
ORDER BY Request_Date;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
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
Request_Status VARCHAR(20),
Review_Note VARCHAR(40)
);
OPEN cur_requests;
request_loop: LOOP
FETCH cur_requests
INTO v_request_id, v_student_id, v_mentor_id,
v_request_date, v_status;
IF v_done THEN
LEAVE request_loop;
END IF;
INSERT INTO tmp_request_report
VALUES (v_request_id, v_student_id, v_mentor_id,
v_request_date, v_status,
CASE WHEN v_status = 'Pending'
THEN 'Needs mentor response'
ELSE 'No action pending' END);
END LOOP;
CLOSE cur_requests;
SELECT r.Request_ID,
CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
CONCAT(m.First_Name, ' ', m.Last_Name) AS Mentor_Name,
r.Request_Date, r.Request_Status, r.Review_Note
FROM tmp_request_report r
JOIN Student s ON s.Student_ID = r.Student_ID
JOIN Mentor m ON m.Mentor_ID = r.Mentor_ID
ORDER BY r.Request_Date;
DROP TEMPORARY TABLE IF EXISTS tmp_request_report;
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
CREATE PROCEDURE sp_cursor_mentor_workload_report()
BEGIN
DECLARE v_done BOOLEAN DEFAULT FALSE;
DECLARE v_mentor_id BIGINT;
DECLARE v_mentor_name VARCHAR(130);
DECLARE v_total INT;
DECLARE v_completed INT;
DECLARE v_scheduled INT;
DECLARE cur_mentors CURSOR FOR
SELECT m.Mentor_ID,
CONCAT(m.First_Name, ' ', m.Last_Name),
COUNT(se.Session_ID),
SUM(CASE WHEN se.Session_Status = 'Completed'
THEN 1 ELSE 0 END),
SUM(CASE WHEN se.Session_Status = 'Scheduled'
THEN 1 ELSE 0 END)
FROM Mentor m
LEFT JOIN Mentoring_Session se ON se.Mentor_ID = m.Mentor_ID
GROUP BY m.Mentor_ID, m.First_Name, m.Last_Name
ORDER BY m.Mentor_ID;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
RESIGNAL;
END;
DROP TEMPORARY TABLE IF EXISTS tmp_mentor_workload;
CREATE TEMPORARY TABLE tmp_mentor_workload (
Mentor_ID BIGINT,
Mentor_Name VARCHAR(130),
Total_Sessions INT,
Completed_Sessions INT,
Scheduled_Sessions INT
);
OPEN cur_mentors;
mentor_loop: LOOP
FETCH cur_mentors
INTO v_mentor_id, v_mentor_name, v_total,
v_completed, v_scheduled;
IF v_done THEN
LEAVE mentor_loop;
END IF;
INSERT INTO tmp_mentor_workload
VALUES (v_mentor_id, v_mentor_name,
v_total, v_completed, v_scheduled);
END LOOP;
CLOSE cur_mentors;
SELECT * FROM tmp_mentor_workload
ORDER BY Total_Sessions DESC, Mentor_ID;
DROP TEMPORARY TABLE IF EXISTS tmp_mentor_workload;
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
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
SET p_result = 'Request failed; transaction rolled back';
RESIGNAL;
END;
IF p_request_id IS NULL OR p_student_id IS NULL
OR p_mentor_id IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Request and participant IDs are required';
END IF;
IF p_priority NOT IN ('Low','Normal','High','Urgent')
OR p_priority IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Invalid request priority';
END IF;
START TRANSACTION;
SELECT Student_Status INTO v_student_status
FROM Student WHERE Student_ID = p_student_id;
SELECT Mentor_Status INTO v_mentor_status
FROM Mentor WHERE Mentor_ID = p_mentor_id;
IF v_student_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Only active students can submit requests';
END IF;
IF v_mentor_status <> 'Available' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Selected mentor is not available';
END IF;
INSERT INTO Mentoring_Request
(Request_ID, Student_ID, Mentor_ID, Request_Date,
Request_Message, Request_Status, Priority_Level)
VALUES
(p_request_id, p_student_id, p_mentor_id, CURRENT_TIMESTAMP,
p_message, 'Pending', p_priority);
COMMIT;
SET p_result = 'Mentoring request submitted successfully';
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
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
SET p_result = 'Response failed; transaction rolled back';
RESIGNAL;
END;
IF p_new_status NOT IN ('Accepted','Rejected','Cancelled')
OR p_new_status IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Status must be Accepted, Rejected, or Cancelled';
END IF;
START TRANSACTION;
UPDATE Mentoring_Request
SET Request_Status = p_new_status,
Response_Date = CURRENT_TIMESTAMP
WHERE Request_ID = p_request_id
AND Request_Status = 'Pending';
SET v_rows = ROW_COUNT();
IF v_rows = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Request not found or is not Pending';
END IF;
COMMIT;
SET p_result = 'Request response saved successfully';
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
CREATE FUNCTION fn_mentor_average_rating(p_mentor_id BIGINT)
RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
DECLARE v_average DECIMAL(4,2) DEFAULT 0.00;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
RESIGNAL;
END;
IF p_mentor_id IS NULL OR p_mentor_id <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'A valid Mentor_ID is required';
END IF;
SELECT COALESCE(ROUND(AVG(Rating), 2), 0.00)
INTO v_average
FROM Feedback
WHERE Mentor_ID = p_mentor_id;
RETURN v_average;
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
CREATE FUNCTION fn_student_completed_sessions(p_student_id BIGINT)
RETURNS INT
READS SQL DATA
BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
RESIGNAL;
END;
IF p_student_id IS NULL OR p_student_id <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'A valid Student_ID is required';
END IF;
SELECT COUNT(*)
INTO v_count
FROM Mentoring_Session
WHERE Student_ID = p_student_id
AND Session_Status = 'Completed';
RETURN v_count;
END$$
DELIMITER ;

USE Mentor_Connect;
DELIMITER $$
CREATE TRIGGER trg_feedback_before_insert
BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
DECLARE v_match_count INT DEFAULT 0;
DECLARE v_session_status VARCHAR(20);
IF NEW.Rating < 1 OR NEW.Rating > 5 OR NEW.Rating IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Feedback rating must be between 1 and 5';
END IF;
SELECT COUNT(*), COALESCE(MAX(Session_Status), '')
INTO v_match_count, v_session_status
FROM Mentoring_Session
WHERE Session_ID = NEW.Session_ID
AND Student_ID = NEW.Student_ID
AND Mentor_ID = NEW.Mentor_ID;
IF v_match_count = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Feedback participants do not match the session';
END IF;
IF v_session_status <> 'Completed' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Feedback is allowed only after session completion';
END IF;
END$$
DELIMITER ;

USE Mentor_Connect;
-- Supporting audit table (create once)
CREATE TABLE IF NOT EXISTS Feedback_Audit (
Audit_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
Feedback_ID BIGINT NOT NULL,
Student_ID BIGINT NOT NULL,
Mentor_ID BIGINT NOT NULL,
Rating SMALLINT NOT NULL,
Audit_Time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
DELIMITER $$
CREATE TRIGGER trg_feedback_after_insert_audit
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN
INSERT INTO Feedback_Audit
(Feedback_ID, Student_ID, Mentor_ID, Rating, Audit_Time)
VALUES
(NEW.Feedback_ID, NEW.Student_ID, NEW.Mentor_ID,
NEW.Rating, CURRENT_TIMESTAMP);
END$$
DELIMITER ;

-- Demonstrations (use unused IDs and suitable sample records).
CALL sp_cursor_pending_request_report();
CALL sp_cursor_mentor_workload_report();
-- Example: submit a request with an unused Request_ID, then respond to it.
-- CALL sp_submit_mentoring_request(5002, 1001, 2001, 'I need career guidance in Python', 'High', @request_result);
-- SELECT @request_result AS Result;
-- CALL sp_respond_to_request(5002, 'Accepted', @response_result);
-- SELECT @response_result AS Result;
SELECT fn_mentor_average_rating(2001) AS Average_Rating;
SELECT fn_student_completed_sessions(1001) AS Completed_Sessions;

