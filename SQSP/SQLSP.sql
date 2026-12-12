CREATE DATABASE EMPLOYEE
CREATE TABLE EMPLOYEES (EMPLOYEEID INT IDENTITY(101,1),EMPLOYEENAME VARCHAR(50),DEPARTMENT VARCHAR(50),SALARY INT,CITY VARCHAR(50));
SELECT * FROM EMPLOYEES
INSERT INTO EMPLOYEES (EMPLOYEENAME, DEPARTMENT, SALARY, CITY)
VALUES
( 'Arun', 'HR', 25000, 'Thanjavur'),
( 'Kumar', 'IT', 35000, 'Chennai'),
('Ravi', 'Finance', 30000, 'Coimbatore'),
('Priya', 'IT', 45000, 'Madurai'),
('Divya', 'HR', 28000, 'Trichy'),
('Vijay', 'Sales', 32000, 'Salem'),
('Mani', 'IT', 50000, 'Chennai'),
('Suresh', 'Finance', 40000, 'Erode'),
('Karthik', 'Sales', 27000, 'Thanjavur'),
('Deepa', 'HR', 31000, 'Madurai'),
('Ajith', 'IT', 42000, 'Coimbatore'),
('Meena', 'Finance', 38000, 'Trichy'),
('Santhosh', 'Sales', 29000, 'Salem'),
('Ram', 'IT', 55000, 'Chennai'),
('Naveen', 'HR', 33000, 'Erode'),
('Lakshmi', 'Finance', 35000, 'Madurai'),
('Bala', 'Sales', 26000, 'Thanjavur'),
('Swetha', 'IT', 48000, 'Coimbatore'),
('Dinesh', 'HR', 30000, 'Chennai'),
('Gokul', 'Finance', 45000, 'Salem'),
('Mohan', 'Sales', 34000, 'Trichy'),
('Anitha', 'IT', 52000, 'Erode'),
('Prakash', 'HR', 27000, 'Madurai'),
('Keerthi', 'Finance', 42000, 'Chennai'),
('Surya', 'Sales', 31000, 'Coimbatore'),
('Harish', 'IT', 39000, 'Thanjavur'),
('Nithya', 'HR', 36000, 'Salem'),
('Ganesh', 'Finance', 33000, 'Trichy'),
('Sanjay', 'Sales', 40000, 'Erode'),
('Pavithra', 'IT', 46000, 'Madurai');

CREATE PROCEDURE GETALLEMPLOYEES
AS
BEGIN
SELECT * FROM EMPLOYEES;
END;
EXEC GETALLEMPLOYEES;

CREATE PROCEDURE GETEMPLOYEESBYDEPARTMENT
@DEPARTMENTNAME VARCHAR(30)
AS 
BEGIN SELECT * FROM EMPLOYEES WHERE DEPARTMENT=@DEPARTMENTNAME;
END;
EXEC GETEMPLOYEESBYDEPARTMENT 'HR';

--UPDATE
CREATE PROCEDURE UPDATEEMPLOYEESALARY
@EMPLOYEEID INT,@NEWSALARY INT
AS
BEGIN IF EXISTS (SELECT 1 FROM EMPLOYEES WHERE EMPLOYEEID=@EMPLOYEEID)
BEGIN
UPDATE EMPLOYEES SET SALARY = @NEWSALARY
WHERE EMPLOYEEID=@EMPLOYEEID

PRINT 'SALARY UPDATE SUCCESSFULLY';
END
ELSE
PRINT 'EMPLOYEE NOT FOUND';
END

EXEC UPDATEEMPLOYEESALARY 106, 45000;
SELECT * FROM EMPLOYEES WHERE EMPLOYEEID=101;
 

