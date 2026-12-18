-- Smart Hostel Management System | DBMS Phase 3
-- MySQL 8.0.16 or later (CHECK constraints enforced)
-- Fresh setup script: this drops and recreates the 15 project tables.
-- Run this script before Phase 4. Back up any existing data first.
CREATE DATABASE IF NOT EXISTS smart_hostel;
USE smart_hostel;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS STUDENT_MESS, VISITOR_PASS, VISITOR_PHONE, MAINTENANCE_REQUEST,
  COMPLAINT, PAYMENT, ALLOCATION, MEAL_PLAN, BED, ROOM, HOSTEL, VISITOR, MESS, WARDEN, STUDENT;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE STUDENT (
  student_id BIGINT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(255) NOT NULL UNIQUE,
  course VARCHAR(80) NOT NULL,
  year SMALLINT NOT NULL,
  address_line VARCHAR(150) NOT NULL,
  city VARCHAR(80) NOT NULL,
  state VARCHAR(80) NOT NULL,
  postal_code VARCHAR(12),
  CONSTRAINT chk_student_year CHECK (year BETWEEN 1 AND 8)
) ENGINE=InnoDB;

CREATE TABLE WARDEN (
  warden_id BIGINT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  designation VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE MESS (
  mess_id BIGINT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  location VARCHAR(150) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  CONSTRAINT chk_mess_status CHECK (status IN ('Active','Inactive'))
) ENGINE=InnoDB;

CREATE TABLE HOSTEL (
  hostel_id BIGINT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  block VARCHAR(30) NOT NULL,
  address VARCHAR(200) NOT NULL,
  capacity INT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  warden_id BIGINT NOT NULL,
  mess_id BIGINT NOT NULL,
  CONSTRAINT chk_hostel_capacity CHECK (capacity > 0),
  CONSTRAINT chk_hostel_status CHECK (status IN ('Active','Inactive')),
  CONSTRAINT fk_hostel_warden FOREIGN KEY (warden_id) REFERENCES WARDEN(warden_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_hostel_mess FOREIGN KEY (mess_id) REFERENCES MESS(mess_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ROOM (
  room_id BIGINT PRIMARY KEY,
  hostel_id BIGINT NOT NULL,
  room_number VARCHAR(20) NOT NULL,
  floor SMALLINT NOT NULL,
  type VARCHAR(30) NOT NULL,
  capacity SMALLINT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Available',
  CONSTRAINT uq_room_number UNIQUE (hostel_id, room_number),
  CONSTRAINT chk_room_floor CHECK (floor >= 0),
  CONSTRAINT chk_room_capacity CHECK (capacity > 0),
  CONSTRAINT chk_room_status CHECK (status IN ('Available','Occupied','Maintenance')),
  CONSTRAINT fk_room_hostel FOREIGN KEY (hostel_id) REFERENCES HOSTEL(hostel_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE BED (
  bed_id BIGINT PRIMARY KEY,
  room_id BIGINT NOT NULL,
  bed_number VARCHAR(20) NOT NULL,
  type VARCHAR(30) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Available',
  CONSTRAINT uq_bed_number UNIQUE (room_id, bed_number),
  CONSTRAINT chk_bed_status CHECK (status IN ('Available','Occupied','Maintenance')),
  CONSTRAINT fk_bed_room FOREIGN KEY (room_id) REFERENCES ROOM(room_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ALLOCATION (
  allocation_id BIGINT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  bed_id BIGINT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  CONSTRAINT chk_allocation_dates CHECK (end_date IS NULL OR end_date >= start_date),
  CONSTRAINT chk_allocation_status CHECK (status IN ('Active','Completed','Cancelled')),
  CONSTRAINT fk_allocation_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_allocation_bed FOREIGN KEY (bed_id) REFERENCES BED(bed_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE PAYMENT (
  payment_id BIGINT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_date DATE NOT NULL,
  method VARCHAR(30) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  CONSTRAINT chk_payment_amount CHECK (amount > 0),
  CONSTRAINT chk_payment_status CHECK (status IN ('Pending','Paid','Failed','Refunded')),
  CONSTRAINT fk_payment_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE COMPLAINT (
  complaint_id BIGINT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  category VARCHAR(60) NOT NULL,
  description VARCHAR(500) NOT NULL,
  complaint_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
  status VARCHAR(20) NOT NULL DEFAULT 'Open',
  CONSTRAINT chk_complaint_priority CHECK (priority IN ('Low','Medium','High','Urgent')),
  CONSTRAINT chk_complaint_status CHECK (status IN ('Open','In Progress','Resolved','Closed')),
  CONSTRAINT fk_complaint_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE MAINTENANCE_REQUEST (
  request_id BIGINT PRIMARY KEY,
  complaint_id BIGINT UNIQUE,
  description VARCHAR(500) NOT NULL,
  request_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
  status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  CONSTRAINT chk_maintenance_priority CHECK (priority IN ('Low','Medium','High','Urgent')),
  CONSTRAINT chk_maintenance_status CHECK (status IN ('Pending','Assigned','In Progress','Completed','Cancelled')),
  CONSTRAINT fk_maintenance_complaint FOREIGN KEY (complaint_id) REFERENCES COMPLAINT(complaint_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE VISITOR (
  visitor_id BIGINT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  ID_type VARCHAR(30) NOT NULL,
  ID_number VARCHAR(60) NOT NULL,
  CONSTRAINT uq_visitor_identity UNIQUE (ID_type, ID_number)
) ENGINE=InnoDB;

CREATE TABLE VISITOR_PHONE (
  visitor_id BIGINT NOT NULL,
  phone_number VARCHAR(20) NOT NULL,
  PRIMARY KEY (visitor_id, phone_number),
  CONSTRAINT fk_visitor_phone_visitor FOREIGN KEY (visitor_id) REFERENCES VISITOR(visitor_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE VISITOR_PASS (
  pass_id BIGINT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  visitor_id BIGINT NOT NULL,
  issue_time DATETIME NOT NULL,
  expiry_time DATETIME NOT NULL,
  purpose VARCHAR(200) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  CONSTRAINT chk_pass_expiry CHECK (expiry_time > issue_time),
  CONSTRAINT chk_pass_status CHECK (status IN ('Active','Used','Expired','Cancelled')),
  CONSTRAINT fk_pass_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pass_visitor FOREIGN KEY (visitor_id) REFERENCES VISITOR(visitor_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE MEAL_PLAN (
  plan_id BIGINT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  mess_id BIGINT NOT NULL,
  type VARCHAR(40) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  fee DECIMAL(10,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  CONSTRAINT chk_meal_dates CHECK (end_date IS NULL OR end_date >= start_date),
  CONSTRAINT chk_meal_fee CHECK (fee > 0),
  CONSTRAINT chk_meal_status CHECK (status IN ('Active','Completed','Cancelled')),
  CONSTRAINT fk_meal_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_meal_mess FOREIGN KEY (mess_id) REFERENCES MESS(mess_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE STUDENT_MESS (
  student_id BIGINT NOT NULL,
  mess_id BIGINT NOT NULL,
  service_start_date DATE NOT NULL,
  service_end_date DATE,
  status VARCHAR(20) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (student_id, mess_id, service_start_date),
  CONSTRAINT chk_service_dates CHECK (service_end_date IS NULL OR service_end_date >= service_start_date),
  CONSTRAINT chk_service_status CHECK (status IN ('Active','Inactive','Suspended')),
  CONSTRAINT fk_student_mess_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_student_mess_mess FOREIGN KEY (mess_id) REFERENCES MESS(mess_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Sample records: parent rows first.
INSERT INTO STUDENT VALUES
(1001,'Aarav Sharma','9876500001','aarav@example.com','B.Tech CSE',2,'Model Town','Ludhiana','Punjab','141002'),
(1002,'Priya Verma','9876500002','priya@example.com','B.Tech IT',3,'Civil Lines','Ludhiana','Punjab','141001');

INSERT INTO WARDEN VALUES
(501,'Rajesh Kumar','9811100001','rajesh.warden@example.com','Chief Warden'),
(502,'Sunita Sharma','9811100002','sunita.warden@example.com','Warden');

INSERT INTO MESS VALUES
(601,'Main Mess','Hostel Campus','Active'),
(602,'North Mess','North Block','Active');

INSERT INTO HOSTEL VALUES
(701,'Boys Hostel A','A','Campus Road',200,'Active',501,601),
(702,'Boys Hostel B','B','Campus Road',150,'Active',502,601);

INSERT INTO ROOM VALUES
(801,701,'101',1,'Double',2,'Occupied'),
(802,701,'102',1,'Single',1,'Available'),
(803,702,'201',2,'Triple',3,'Available');

INSERT INTO BED VALUES
(901,801,'A','Single','Occupied'),
(902,801,'B','Single','Occupied'),
(903,802,'A','Single','Available'),
(904,803,'A','Single','Available');

INSERT INTO ALLOCATION VALUES
(1101,1001,901,'2026-08-01',NULL,'Active'),
(1102,1002,902,'2026-08-02',NULL,'Active');

INSERT INTO PAYMENT VALUES
(1201,1001,45000.00,'2026-08-05','UPI','Paid'),
(1202,1002,45000.00,'2026-08-06','Bank Transfer','Paid');

INSERT INTO COMPLAINT VALUES
(1301,1001,'Electrical','Fan is not working in room 101','2026-09-10 10:30:00','Medium','Open'),
(1302,1002,'Plumbing','Washroom tap is leaking','2026-09-11 09:00:00','High','In Progress');

INSERT INTO MAINTENANCE_REQUEST VALUES
(1401,1301,'Repair the fan in room 101','2026-09-10 11:00:00','Medium','Assigned'),
(1402,NULL,'Routine corridor light inspection','2026-09-12 08:00:00','Low','Pending');

INSERT INTO VISITOR VALUES
(1501,'Amit Sharma','Aadhaar','XXXX-XXXX-1234'),
(1502,'Neha Verma','Driving Licence','DL-0123456');

INSERT INTO VISITOR_PHONE VALUES
(1501,'9898000001'),(1501,'9898000002'),(1502,'9898000003');

INSERT INTO VISITOR_PASS VALUES
(1601,1001,1501,'2026-09-15 10:00:00','2026-09-15 18:00:00','Family visit','Active'),
(1602,1002,1502,'2026-09-16 11:00:00','2026-09-16 17:00:00','Personal visit','Used');

INSERT INTO MEAL_PLAN VALUES
(1701,1001,601,'Standard','2026-08-01','2026-12-31',25000.00,'Active'),
(1702,1002,601,'Standard','2026-08-01','2026-12-31',25000.00,'Active');

INSERT INTO STUDENT_MESS VALUES
(1001,601,'2026-08-01',NULL,'Active'),
(1002,601,'2026-08-01',NULL,'Active');

-- NOTE: BED 902 is Occupied because allocation 1102 is Active.
-- Active-allocation uniqueness (one active bed per student and one student per bed)
-- is enforced by the Phase 4 trigger layer. Run Phase 4 after this script.

-- Q1: confirm created tables and row counts.
SHOW TABLES;
SELECT 'STUDENT' AS table_name, COUNT(*) AS rows_present FROM STUDENT
UNION ALL SELECT 'HOSTEL', COUNT(*) FROM HOSTEL
UNION ALL SELECT 'ROOM', COUNT(*) FROM ROOM
UNION ALL SELECT 'BED', COUNT(*) FROM BED
UNION ALL SELECT 'ALLOCATION', COUNT(*) FROM ALLOCATION
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM PAYMENT
UNION ALL SELECT 'COMPLAINT', COUNT(*) FROM COMPLAINT
UNION ALL SELECT 'MAINTENANCE_REQUEST', COUNT(*) FROM MAINTENANCE_REQUEST
UNION ALL SELECT 'VISITOR', COUNT(*) FROM VISITOR
UNION ALL SELECT 'VISITOR_PHONE', COUNT(*) FROM VISITOR_PHONE
UNION ALL SELECT 'VISITOR_PASS', COUNT(*) FROM VISITOR_PASS
UNION ALL SELECT 'MESS', COUNT(*) FROM MESS
UNION ALL SELECT 'MEAL_PLAN', COUNT(*) FROM MEAL_PLAN
UNION ALL SELECT 'STUDENT_MESS', COUNT(*) FROM STUDENT_MESS
UNION ALL SELECT 'WARDEN', COUNT(*) FROM WARDEN;

-- Q2: student allocation with bed, room and hostel.
SELECT s.student_id, s.name, h.name AS hostel_name, r.room_number,
       b.bed_number, a.start_date, a.status
FROM ALLOCATION a
JOIN STUDENT s ON s.student_id = a.student_id
JOIN BED b ON b.bed_id = a.bed_id
JOIN ROOM r ON r.room_id = b.room_id
JOIN HOSTEL h ON h.hostel_id = r.hostel_id
ORDER BY s.student_id;

-- Q3: student payment history.
SELECT s.name, p.payment_id, p.amount, p.payment_date, p.method, p.status
FROM STUDENT s JOIN PAYMENT p ON p.student_id = s.student_id
ORDER BY p.payment_date;

-- Q4: complaints and optional maintenance requests.
SELECT c.complaint_id, s.name AS student_name, c.category, c.status AS complaint_status,
       mr.request_id, mr.status AS maintenance_status
FROM COMPLAINT c
JOIN STUDENT s ON s.student_id = c.student_id
LEFT JOIN MAINTENANCE_REQUEST mr ON mr.complaint_id = c.complaint_id;

-- Q5: visitor pass with visitor and student.
SELECT vp.pass_id, s.name AS registered_by, v.name AS visitor_name,
       vp.issue_time, vp.expiry_time, vp.status
FROM VISITOR_PASS vp
JOIN STUDENT s ON s.student_id = vp.student_id
JOIN VISITOR v ON v.visitor_id = vp.visitor_id;

-- Q6: meal plans and mess.
SELECT s.name, mp.type, m.name AS mess_name, mp.start_date, mp.end_date, mp.fee
FROM MEAL_PLAN mp
JOIN STUDENT s ON s.student_id = mp.student_id
JOIN MESS m ON m.mess_id = mp.mess_id;

-- Q7: student-mess M:N relationship.
SELECT s.name, m.name AS mess_name, sm.service_start_date, sm.service_end_date, sm.status
FROM STUDENT_MESS sm
JOIN STUDENT s ON s.student_id = sm.student_id
JOIN MESS m ON m.mess_id = sm.mess_id;

-- Q8: derived room occupancy (do not store occupancy redundantly).
SELECT r.room_id, r.room_number, r.capacity,
       COUNT(CASE WHEN a.status = 'Active' THEN 1 END) AS occupied_beds
FROM ROOM r
LEFT JOIN BED b ON b.room_id = r.room_id
LEFT JOIN ALLOCATION a ON a.bed_id = b.bed_id
GROUP BY r.room_id, r.room_number, r.capacity;

-- Q9: FK metadata check.
SELECT TABLE_NAME, COLUMN_NAME, CONSTRAINT_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE() AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

-- Q10: dependency-preservation spot checks (each query should return no rows).
SELECT student_id, COUNT(*) AS active_allocations
FROM ALLOCATION WHERE status='Active'
GROUP BY student_id HAVING COUNT(*) > 1;
SELECT bed_id, COUNT(*) AS active_allocations
FROM ALLOCATION WHERE status='Active'
GROUP BY bed_id HAVING COUNT(*) > 1;
SELECT student_id, COUNT(*) AS active_plans
FROM MEAL_PLAN WHERE status='Active'
GROUP BY student_id HAVING COUNT(*) > 1;

-- Constraint tests: execute separately; each statement is expected to fail.
-- INSERT INTO PAYMENT VALUES (1299,1001,-10.00,'2026-09-20','Cash','Paid'); -- CHECK
-- INSERT INTO PAYMENT VALUES (1298,9999,100.00,'2026-09-20','Cash','Paid'); -- FOREIGN KEY
-- INSERT INTO STUDENT VALUES (1001,'Duplicate','999','duplicate@example.com','BTech',1,'A','L','Punjab','141001'); -- PRIMARY KEY





-- SMART HOSTEL MANAGEMENT SYSTEM | PHASE 4
-- MySQL 8.0.16+ | Run Phase 3 SQL first.
USE smart_hostel;

-- Drop objects to make this script safely re-runnable.
DROP TRIGGER IF EXISTS trg_validate_bed_allocation;
DROP TRIGGER IF EXISTS trg_validate_allocation_update;
DROP TRIGGER IF EXISTS trg_sync_bed_after_allocation_update;
DROP TRIGGER IF EXISTS trg_validate_payment_update;
DROP PROCEDURE IF EXISTS sp_student_allocation_summary;
DROP PROCEDURE IF EXISTS sp_open_complaint_report;
DROP PROCEDURE IF EXISTS sp_allocate_bed;
DROP PROCEDURE IF EXISTS sp_register_complaint;
DROP FUNCTION IF EXISTS fn_room_occupancy_percentage;
DROP FUNCTION IF EXISTS fn_student_total_paid;

DELIMITER $$

-- CURSOR 1: process every student, including students with no allocations.
CREATE PROCEDURE sp_student_allocation_summary()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_student_id BIGINT;
  DECLARE v_student_name VARCHAR(100);
  DECLARE v_total INT DEFAULT 0;
  DECLARE v_active INT DEFAULT 0;
  DECLARE cur_students CURSOR FOR
    SELECT student_id, name FROM STUDENT ORDER BY student_id;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  DROP TEMPORARY TABLE IF EXISTS tmp_student_allocation_summary;
  CREATE TEMPORARY TABLE tmp_student_allocation_summary (
    student_id BIGINT, student_name VARCHAR(100),
    total_allocations INT, active_allocations INT,
    allocation_status VARCHAR(40)
  );

  OPEN cur_students;
  student_loop: LOOP
    FETCH cur_students INTO v_student_id, v_student_name;
    IF v_done = 1 THEN LEAVE student_loop; END IF;

    SELECT COUNT(*), COALESCE(SUM(status='Active'),0)
      INTO v_total, v_active
    FROM ALLOCATION WHERE student_id = v_student_id;

    INSERT INTO tmp_student_allocation_summary
    VALUES (v_student_id, v_student_name, v_total, v_active,
      CASE WHEN v_active=1 THEN 'Currently Allocated'
           WHEN v_active=0 THEN 'No Active Allocation'
           ELSE 'DATA ERROR: Multiple Active Allocations' END);
  END LOOP;
  CLOSE cur_students;
  SELECT * FROM tmp_student_allocation_summary ORDER BY student_id;
  DROP TEMPORARY TABLE tmp_student_allocation_summary;
END$$

-- CURSOR 2: review unresolved complaints one row at a time.
CREATE PROCEDURE sp_open_complaint_report()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_complaint_id BIGINT;
  DECLARE v_student_id BIGINT;
  DECLARE v_category VARCHAR(60);
  DECLARE v_priority VARCHAR(20);
  DECLARE v_status VARCHAR(20);
  DECLARE v_request_count INT DEFAULT 0;
  DECLARE v_action VARCHAR(40);
  DECLARE cur_complaints CURSOR FOR
    SELECT complaint_id, student_id, category, priority, status
    FROM COMPLAINT
    WHERE status IN ('Open','In Progress')
    ORDER BY complaint_id;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  DROP TEMPORARY TABLE IF EXISTS tmp_complaint_report;
  CREATE TEMPORARY TABLE tmp_complaint_report (
    complaint_id BIGINT, student_id BIGINT, category VARCHAR(60),
    priority VARCHAR(20), complaint_status VARCHAR(20),
    linked_requests INT, attention_level VARCHAR(40)
  );

  OPEN cur_complaints;
  complaint_loop: LOOP
    FETCH cur_complaints INTO v_complaint_id, v_student_id,
      v_category, v_priority, v_status;
    IF v_done = 1 THEN LEAVE complaint_loop; END IF;

    SELECT COUNT(*) INTO v_request_count
    FROM MAINTENANCE_REQUEST WHERE complaint_id = v_complaint_id;

    SET v_action = CASE
      WHEN v_priority='Urgent' THEN 'Immediate Attention'
      WHEN v_priority='High' THEN 'High Priority'
      WHEN v_request_count=0 THEN 'Needs Maintenance Link'
      ELSE 'Under Processing' END;

    INSERT INTO tmp_complaint_report
    VALUES (v_complaint_id, v_student_id, v_category, v_priority,
            v_status, v_request_count, v_action);
  END LOOP;
  CLOSE cur_complaints;
  SELECT * FROM tmp_complaint_report ORDER BY complaint_id;
  DROP TEMPORARY TABLE tmp_complaint_report;
END$$

-- PROCEDURE 1: allocate an available bed safely and atomically.
CREATE PROCEDURE sp_allocate_bed(
  IN p_allocation_id BIGINT, IN p_student_id BIGINT, IN p_bed_id BIGINT,
  IN p_start_date DATE, IN p_end_date DATE, OUT p_message VARCHAR(250)
)
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    GET DIAGNOSTICS CONDITION 1 @alloc_error = MESSAGE_TEXT;
    SET p_message = CONCAT('FAILED: ', @alloc_error);
  END;

  SET p_message='FAILED: allocation not completed';
  IF p_allocation_id IS NULL OR p_student_id IS NULL OR p_bed_id IS NULL
     OR p_start_date IS NULL OR (p_end_date IS NOT NULL AND p_end_date < p_start_date) THEN
    SET p_message='FAILED: invalid allocation details';
  ELSE
    START TRANSACTION;
    SELECT COUNT(*) INTO v_count FROM STUDENT WHERE student_id=p_student_id;
    IF v_count=0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student does not exist';
    END IF;
    SELECT COUNT(*) INTO v_count FROM BED
      WHERE bed_id=p_bed_id AND status='Available' FOR UPDATE;
    IF v_count=0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bed does not exist or is not available';
    END IF;
    SELECT COUNT(*) INTO v_count FROM ALLOCATION
      WHERE student_id=p_student_id AND status='Active';
    IF v_count>0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student already has an active allocation';
    END IF;

    INSERT INTO ALLOCATION(allocation_id,student_id,bed_id,start_date,end_date,status)
    VALUES(p_allocation_id,p_student_id,p_bed_id,p_start_date,p_end_date,'Active');
    UPDATE BED SET status='Occupied' WHERE bed_id=p_bed_id;
    COMMIT;
    SET p_message='SUCCESS: bed allocated; BED status changed to Occupied';
  END IF;
END$$

-- PROCEDURE 2: insert complaint and optional linked maintenance request.
CREATE PROCEDURE sp_register_complaint(
  IN p_complaint_id BIGINT, IN p_student_id BIGINT,
  IN p_category VARCHAR(60), IN p_description VARCHAR(500),
  IN p_priority VARCHAR(20), IN p_request_id BIGINT,
  IN p_request_description VARCHAR(500), OUT p_message VARCHAR(250)
)
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    GET DIAGNOSTICS CONDITION 1 @complaint_error = MESSAGE_TEXT;
    SET p_message=CONCAT('FAILED: ',@complaint_error);
  END;

  SET p_message='FAILED: complaint not registered';
  SELECT COUNT(*) INTO v_count FROM STUDENT WHERE student_id=p_student_id;
  IF v_count=0 THEN
    SET p_message='FAILED: student does not exist';
  ELSEIF p_complaint_id IS NULL OR p_category IS NULL OR TRIM(p_category)=''
     OR p_description IS NULL OR TRIM(p_description)=''
     OR p_priority NOT IN ('Low','Medium','High','Urgent') THEN
    SET p_message='FAILED: complaint details are invalid';
  ELSE
    START TRANSACTION;
    INSERT INTO COMPLAINT
      (complaint_id,student_id,category,description,complaint_date,priority,status)
    VALUES(p_complaint_id,p_student_id,p_category,p_description,
           NOW(),p_priority,'Open');

    IF p_request_id IS NOT NULL THEN
      IF p_request_description IS NULL OR TRIM(p_request_description)='' THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Maintenance request description is required';
      END IF;
      INSERT INTO MAINTENANCE_REQUEST
        (request_id,complaint_id,description,request_date,priority,status)
      VALUES(p_request_id,p_complaint_id,p_request_description,NOW(),p_priority,'Pending');
    END IF;
    COMMIT;
    SET p_message='SUCCESS: complaint registered';
  END IF;
END$$

-- FUNCTION 1: occupancy is derived from beds with active allocations.
CREATE FUNCTION fn_room_occupancy_percentage(p_room_id BIGINT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
  DECLARE v_room_count INT DEFAULT 0;
  DECLARE v_capacity INT DEFAULT 0;
  DECLARE v_occupied INT DEFAULT 0;
  IF p_room_id IS NULL OR p_room_id<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Room id must be positive';
  END IF;
  SELECT COUNT(*), COALESCE(MAX(capacity),0)
    INTO v_room_count,v_capacity FROM ROOM WHERE room_id=p_room_id;
  IF v_room_count=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Room does not exist';
  END IF;
  SELECT COUNT(DISTINCT b.bed_id) INTO v_occupied
  FROM BED b JOIN ALLOCATION a ON a.bed_id=b.bed_id
  WHERE b.room_id=p_room_id AND a.status='Active';
  IF v_capacity=0 THEN RETURN 0.00; END IF;
  RETURN ROUND(v_occupied*100.0/v_capacity,2);
END$$

-- FUNCTION 2: sum only payments whose status is Paid.
CREATE FUNCTION fn_student_total_paid(p_student_id BIGINT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
  DECLARE v_exists INT DEFAULT 0;
  DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
  IF p_student_id IS NULL OR p_student_id<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student id must be positive';
  END IF;
  SELECT COUNT(*) INTO v_exists FROM STUDENT WHERE student_id=p_student_id;
  IF v_exists=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student does not exist';
  END IF;
  SELECT COALESCE(SUM(amount),0.00) INTO v_total
  FROM PAYMENT WHERE student_id=p_student_id AND status='Paid';
  RETURN v_total;
END$$

-- TRIGGER 1: enforce one active allocation per student and per bed.
CREATE TRIGGER trg_validate_bed_allocation
BEFORE INSERT ON ALLOCATION
FOR EACH ROW
BEGIN
  DECLARE v_bed_status VARCHAR(20) DEFAULT NULL;
  DECLARE v_count INT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_bed_status=NULL;

  SELECT status INTO v_bed_status FROM BED WHERE bed_id=NEW.bed_id;
  IF v_bed_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation rejected: bed does not exist';
  ELSEIF v_bed_status<>'Available' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation rejected: bed is not Available';
  END IF;

  IF NEW.status='Active' THEN
    SELECT COUNT(*) INTO v_count FROM ALLOCATION
      WHERE bed_id=NEW.bed_id AND status='Active';
    IF v_count>0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation rejected: bed already allocated';
    END IF;
    SELECT COUNT(*) INTO v_count FROM ALLOCATION
      WHERE student_id=NEW.student_id AND status='Active';
    IF v_count>0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation rejected: student already has an active bed';
    END IF;
  END IF;
  IF NEW.end_date IS NOT NULL AND NEW.end_date<NEW.start_date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='End date cannot be before start date';
  END IF;
END$$

-- Extra integrity trigger: apply the same rule to direct allocation updates.
CREATE TRIGGER trg_validate_allocation_update
BEFORE UPDATE ON ALLOCATION
FOR EACH ROW
BEGIN
  DECLARE v_count INT DEFAULT 0;
  IF NEW.status='Active' THEN
    SELECT COUNT(*) INTO v_count FROM ALLOCATION
      WHERE student_id=NEW.student_id AND status='Active'
        AND allocation_id<>OLD.allocation_id;
    IF v_count>0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Update rejected: student already has an active allocation';
    END IF;
    SELECT COUNT(*) INTO v_count FROM ALLOCATION
      WHERE bed_id=NEW.bed_id AND status='Active'
        AND allocation_id<>OLD.allocation_id;
    IF v_count>0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Update rejected: bed already allocated';
    END IF;
  END IF;
END$$

-- Extra integrity trigger: keep BED availability aligned after allocation status changes.
CREATE TRIGGER trg_sync_bed_after_allocation_update
AFTER UPDATE ON ALLOCATION
FOR EACH ROW
BEGIN
  IF OLD.status='Active' AND NEW.status<>'Active' THEN
    UPDATE BED SET status='Available' WHERE bed_id=OLD.bed_id;
  ELSEIF OLD.status<>'Active' AND NEW.status='Active' THEN
    UPDATE BED SET status='Occupied' WHERE bed_id=NEW.bed_id;
  END IF;
END$$

-- TRIGGER 2: protect payment updates and prevent paid -> pending/failed.
CREATE TRIGGER trg_validate_payment_update
BEFORE UPDATE ON PAYMENT
FOR EACH ROW
BEGIN
  IF NEW.amount<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment amount must be positive';
  END IF;
  IF NEW.payment_date>CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment date cannot be in the future';
  END IF;
  IF OLD.status='Paid' AND NEW.status IN ('Pending','Failed') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='A Paid payment cannot be changed back to Pending or Failed';
  END IF;
END$$
DELIMITER ;

-- DEMONSTRATION CALLS: use fresh IDs that do not exist in Phase 3 sample rows.
-- Student 1003 and bed 903 are added for a successful allocation example.
INSERT INTO STUDENT
(student_id,name,phone,email,course,year,address_line,city,state,postal_code)
VALUES(1003,'Kabir Singh','9876500003','kabir@example.com','B.Tech CSE',1,
       'Green Avenue','Ludhiana','Punjab','141003');

-- A pending payment is used so the payment-update trigger can be demonstrated.
INSERT INTO PAYMENT(payment_id,student_id,amount,payment_date,method,status)
VALUES(1203,1003,15000.00,CURDATE(),'UPI','Pending');

CALL sp_student_allocation_summary();
CALL sp_open_complaint_report();

SET @msg='';
CALL sp_allocate_bed(1103,1003,903,CURDATE(),NULL,@msg);
SELECT @msg AS allocation_result;

SET @msg='';
CALL sp_register_complaint(1303,1003,'Cleaning','Common area needs cleaning',
                           'Medium',1403,'Arrange cleaning staff',@msg);
SELECT @msg AS complaint_result;

SELECT room_id,room_number,fn_room_occupancy_percentage(room_id) AS occupancy_percentage
FROM ROOM ORDER BY room_id;

SELECT student_id,name,fn_student_total_paid(student_id) AS total_paid
FROM STUDENT ORDER BY student_id;

UPDATE PAYMENT SET status='Paid' WHERE payment_id=1203;
SELECT payment_id,student_id,amount,status FROM PAYMENT WHERE payment_id=1203;

-- NEGATIVE TESTS (run separately; each should raise SQLSTATE 45000):
-- 1) This student already has an active allocation:
-- CALL sp_allocate_bed(1104,1001,904,CURDATE(),NULL,@msg);
-- 2) This payment is Paid and cannot revert to Pending:
-- UPDATE PAYMENT SET status='Pending' WHERE payment_id=1201;
-- 3) This bed is occupied:
-- INSERT INTO ALLOCATION(allocation_id,student_id,bed_id,start_date,status)
-- VALUES(1199,1003,901,CURDATE(),'Active');
