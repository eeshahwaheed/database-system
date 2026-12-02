USE UniversityDB;

DROP TABLE IF EXISTS Students;
CREATE TABLE Students (
    StudentID INT PRIMARY KEY ,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Department VARCHAR(50),
    Semester INT,
    CGPA DECIMAL(3,2)
);

INSERT INTO Students (StudentID, FirstName, LastName, Department, Semester, CGPA) VALUES
(1, 'Ali', 'Akhtar', 'CS', 2, 3.00),
(2, 'Fatima', 'Arshad', 'CS', 3, 4.00),
(3, 'Ahmed', 'Saeed', 'CS', 5, 2.14),
(4, 'Asad', 'Ullah', 'SE', 3, 2.00),
(5, 'Saad', 'Zaheer', 'CS', 1, 4.00),
(6, 'Eeshah', 'Waheed', 'CS', 2, 3.74);

SELECT * FROM Students;

SELECT FirstName,Department,CGPA from Students;

SELECT * FROM Students
WHERE Department = 'CS';

SELECT * FROM Students
WHERE CGPA > 3;

INSERT INTO Students (StudentID, FirstName, LastName, Department, Semester, CGPA) VALUES
('7', 'Amna', 'Waheed', 'CS', 2, 3.01),
('8', 'Hamid', 'Ali', 'SE', 3, 1.94),
('9', 'Isla', 'Khan', 'CS', 5, 2.87);

SELECT * FROM Students;