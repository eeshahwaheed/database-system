CREATE DATABASE IF NOT EXISTS Community_db;
USE Community_db;

DROP TABLE IF EXISTS Feedback;
DROP TABLE IF EXISTS Appointments;
DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS Users;

-- 1. Create Users Table (Beneficiaries, Volunteers, Admins)
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('Beneficiary', 'Volunteer', 'Admin')), 
    phone VARCHAR(20),
    preferred_identity VARCHAR(50) DEFAULT 'Undisclosed',
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Create Courses Table (Educational & Skill Tracks)
CREATE TABLE Courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_title VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT,
    difficulty_level VARCHAR(20) DEFAULT 'Basic' CHECK (difficulty_level IN ('Basic', 'Intermediate', 'Advanced')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Create Enrollments Table (M:N relationship between Beneficiaries & Courses)
CREATE TABLE Enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    beneficiary_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    progress_percentage INT DEFAULT 0 CHECK (progress_percentage BETWEEN 0 AND 100),
    completion_status VARCHAR(20) DEFAULT 'Enrolled' CHECK (completion_status IN ('Enrolled', 'In Progress', 'Completed')),
    FOREIGN KEY (beneficiary_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Courses(course_id) ON DELETE CASCADE,
    UNIQUE (beneficiary_id, course_id)
);

-- 4. Create Appointments Table (Booking system connecting Beneficiaries & Volunteers)
CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    beneficiary_id INT NOT NULL,
    volunteer_id INT NOT NULL,
    slot_time DATETIME NOT NULL,
    session_topic VARCHAR(150) NOT NULL,
    status VARCHAR(20) DEFAULT 'Pending' CHECK (status IN ('Pending', 'Confirmed', 'Completed', 'Cancelled')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (beneficiary_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (volunteer_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 5. Create Feedback Table (Tracks system benefits & outcomes)
CREATE TABLE Feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id) ON DELETE CASCADE
);

-- ==========================================
-- 1. INSERT USERS (Beneficiaries, Volunteers, Admins)
-- ==========================================
INSERT INTO Users (full_name, email, password, role, phone, preferred_identity) VALUES
-- Beneficiaries 
('Zara Ahmed', 'zara@example.com', 'hash_pass1', 'Beneficiary', '+923001234567', 'Transgender Woman'),
('Sami Khan', 'sami@example.com', 'hash_pass2', 'Beneficiary', '+923007654321', 'Intersex'),
('Ayesha Malik', 'ayesha@example.com', 'hash_pass3', 'Beneficiary', '+923011112222', 'Transgender Man'),
('Bilal Shah', 'bilal@example.com', 'hash_pass4', 'Beneficiary', '+923023334444', 'Non-Binary'),
('Hina Tariq', 'hina@example.com', 'hash_pass5', 'Beneficiary', '+923035556666', 'Female (Older Adult)'),
('Danyal Noor', 'danyal@example.com', 'hash_pass6', 'Beneficiary', '+923047778888', 'Intersex'),

-- Volunteers (Activists, Educators, Professionals)
('Dr. Sarah Gill', 'sarah.gill@platform.org', 'hash_pass7', 'Volunteer', '+923331112233', 'Transgender Woman'),
('Aisha Mughal', 'aisha.mughal@platform.org', 'hash_pass8', 'Volunteer', '+923334445566', 'Transgender Woman'),
('Nisha Rao', 'nisha.rao@platform.org', 'hash_pass9', 'Volunteer', '+923337778899', 'Transgender Woman'),
('Jannat Ali', 'jannat.ali@platform.org', 'hash_pass10', 'Volunteer', '+923342223344', 'Transgender Woman'),
('Nadeem Kashish', 'nadeem.kashish@platform.org', 'hash_pass11', 'Volunteer', '+923355556677', 'Transgender Person'),
('Nayyab Ali', 'nayyab.ali@platform.org', 'hash_pass12', 'Volunteer', '+923368889900', 'Transgender Woman'),

-- Admins
('System Admin One', 'admin1@platform.org', 'admin_pass1', 'Admin', '+923219998877', 'Undisclosed'),
('System Admin Two', 'admin2@platform.org', 'admin_pass2', 'Admin', '+923224443322', 'Undisclosed');


-- ==========================================
-- 2. INSERT COURSES (Educational & Skill Tracks)
-- ==========================================
INSERT INTO Courses (course_title, category, description, difficulty_level) VALUES
('Basic Digital Literacy', 'Technology', 'Introductory computer navigation and web tools', 'Basic'),
('Foundational Literacy & Writing', 'Education', 'Basic reading, writing, and communication skills', 'Basic'),
('Elementary Mathematics', 'Education', 'Basic arithmetic, counting, and problem-solving', 'Basic'),
('Resume & Interview Prep', 'Career Support', 'Building simple CVs and preparing for job interviews', 'Intermediate'),
('English Conversational Skills', 'Education', 'Spoken English practice for everyday interactions', 'Basic'),
('Introduction to Python Programming', 'Technology', 'Beginner-friendly coding fundamentals', 'Intermediate'),
('Financial Literacy & Budgeting', 'Life Skills', 'Managing personal finances, savings, and banking basics', 'Basic'),
('Legal Rights & Advocacy Basics', 'Legal Support', 'Understanding fundamental constitutional and legal protections', 'Basic');


-- ==========================================
-- 3. INSERT ENROLLMENTS (Beneficiaries linked to Courses)
-- ==========================================
INSERT INTO Enrollments (beneficiary_id, course_id, enrollment_date, progress_percentage, completion_status) VALUES
(1, 1, '2026-10-01', 85, 'In Progress'),
(1, 4, '2026-10-10', 100, 'Completed'),
(2, 2, '2026-10-05', 40, 'In Progress'),
(2, 3, '2026-10-12', 10, 'Enrolled'),
(3, 1, '2026-10-15', 100, 'Completed'),
(3, 8, '2026-10-18', 60, 'In Progress'),
(4, 6, '2026-10-20', 25, 'In Progress'),
(5, 2, '2026-10-22', 90, 'In Progress');


-- ==========================================
-- 4. INSERT APPOINTMENTS (Beneficiaries booked with Volunteers)
-- ==========================================
INSERT INTO Appointments (beneficiary_id, volunteer_id, slot_time, session_topic, status) VALUES
(1, 7, '2026-11-12 10:00:00', 'Health & Wellness Guidance', 'Completed'),
(1, 8, '2026-11-15 14:00:00', 'Policy & Rights Consultation', 'Confirmed'),
(2, 9, '2026-11-14 11:30:00', 'Legal Assistance & Support', 'Completed'),
(2, 10, '2026-11-16 09:00:00', 'Educational Tutoring', 'Pending'),
(3, 11, '2026-11-12 15:00:00', 'Social Support & Counseling', 'Completed'),
(4, 12, '2026-11-17 13:00:00', 'Community Advocacy Training', 'Confirmed');


-- ==========================================
-- 5. INSERT FEEDBACK (Linked to completed appointments)
-- ==========================================
INSERT INTO Feedback (appointment_id, rating, comments) VALUES
(1, 5, 'Invaluable medical and health guidance. Truly appreciated!'),
(3, 5, 'Very clear legal advice, made me feel much more secure.'),
(5, 4, 'Wonderful counseling session, very encouraging environment.');

SELECT 
    v.full_name AS Volunteer_Name,
    v.preferred_identity AS Identity_Badge,
    COUNT(a.appointment_id) AS Total_Sessions_Handled,
    ROUND(AVG(f.rating), 2) AS Average_Feedback_Rating
FROM Users v
JOIN Appointments a ON v.user_id = a.volunteer_id
LEFT JOIN Feedback f ON a.appointment_id = f.appointment_id
WHERE v.role = 'Volunteer'
GROUP BY v.user_id, v.full_name, v.preferred_identity
ORDER BY Total_Sessions_Handled DESC;


SELECT 
    b.full_name AS Beneficiary_Name,
    c.course_title AS Enrolled_Course,
    c.category AS Course_Category,
    e.progress_percentage AS Progress_Pct,
    e.completion_status AS Status
FROM Enrollments e
JOIN Users b ON e.beneficiary_id = b.user_id
JOIN Courses c ON e.course_id = c.course_id
WHERE b.role = 'Beneficiary'
ORDER BY e.progress_percentage DESC;

SELECT 
    (SELECT COUNT(*) FROM Users WHERE role = 'Beneficiary') AS Total_Beneficiaries,
    (SELECT COUNT(*) FROM Users WHERE role = 'Volunteer') AS Total_Volunteers,
    (SELECT COUNT(*) FROM Courses) AS Total_Active_Courses,
    (SELECT COUNT(*) FROM Appointments WHERE status = 'Completed') AS Completed_Sessions,
    (SELECT ROUND(AVG(rating), 2) FROM Feedback) AS Platform_Avg_Rating;


-- ==========================================
-- 6. ALTER TABLE (DDL evolution from slides)
-- ==========================================
-- Add a column with a DEFAULT value so existing rows are filled safely
ALTER TABLE Courses ADD COLUMN schedule VARCHAR(60) DEFAULT 'Flexible Schedule';

-- Add a named CHECK constraint (tested against existing rows)
ALTER TABLE Enrollments ADD CONSTRAINT chk_progress_range CHECK (progress_percentage BETWEEN 0 AND 100);


-- ==========================================
-- 7. SAFE DML: UPDATE & DELETE (with WHERE & IS NULL)
-- ==========================================
-- Preview first, then update progress and mark completed when 100%
SELECT enrollment_id, beneficiary_id, course_id, progress_percentage, completion_status
FROM Enrollments
WHERE enrollment_id = 1;

UPDATE Enrollments
SET progress_percentage = 100,
    completion_status = 'Completed'
WHERE enrollment_id = 1;

-- Safe NULL check example (never use = NULL)
SELECT feedback_id, appointment_id, rating
FROM Feedback
WHERE comments IS NULL;

-- Delete cancelled appointments (none currently, safe pattern)
DELETE FROM Appointments
WHERE status = 'Cancelled';


-- ==========================================
-- 8. TRANSACTIONS (TCL): COMMIT, ROLLBACK, SAVEPOINT
-- ==========================================

-- A) Atomic transaction that commits: new beneficiary + course enrollment
START TRANSACTION;
INSERT INTO Users (full_name, email, password, role, phone, preferred_identity)
VALUES ('Nadia Farooq', 'nadia.farooq@example.com', 'hash_pass_nadia', 'Beneficiary', '+923059988776', 'Female');

SET @nadia_id = LAST_INSERT_ID();

INSERT INTO Enrollments (beneficiary_id, course_id, enrollment_date, progress_percentage, completion_status)
VALUES (@nadia_id, 2, CURDATE(), 0, 'Enrolled');
COMMIT;

-- B) Full ROLLBACK demo:
-- Zara (user_id = 1) is already enrolled in course_id = 1 (UNIQUE (beneficiary_id, course_id)).
-- If a statement fails in MySQL, earlier pending statements stay open until ROLLBACK is run.
START TRANSACTION;
INSERT INTO Appointments (beneficiary_id, volunteer_id, slot_time, session_topic, status)
VALUES (1, 7, '2026-12-05 10:00:00', 'Follow-up Session', 'Pending');

-- Uncomment the line below to trigger ER_DUP_ENTRY, then run ROLLBACK:
-- INSERT INTO Enrollments (beneficiary_id, course_id, enrollment_date) VALUES (1, 1, CURDATE());
ROLLBACK;

-- C) SAVEPOINT & ROLLBACK TO for partial undo:
-- Insert an appointment, save a point, update status, roll back only to the savepoint, then COMMIT.
START TRANSACTION;
INSERT INTO Appointments (beneficiary_id, volunteer_id, slot_time, session_topic, status)
VALUES (2, 8, '2026-12-06 11:00:00', 'Mentorship Check-in', 'Pending');

SET @appt_sp_id = LAST_INSERT_ID();
SAVEPOINT sp_before_status;

UPDATE Appointments
SET status = 'Confirmed'
WHERE appointment_id = @appt_sp_id;

-- Undo only the status change back to 'Pending', keeping the inserted appointment
ROLLBACK TO SAVEPOINT sp_before_status;
COMMIT;


-- ==========================================
-- 9. CONCURRENCY & ROW LOCKING (SELECT ... FOR UPDATE)
-- ==========================================
START TRANSACTION;
SELECT enrollment_id, progress_percentage, completion_status
FROM Enrollments
WHERE enrollment_id = 2
FOR UPDATE;

UPDATE Enrollments
SET progress_percentage = 100,
    completion_status = 'Completed'
WHERE enrollment_id = 2;
COMMIT;