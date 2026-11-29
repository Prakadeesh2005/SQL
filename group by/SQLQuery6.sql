CREATE TABLE EMPLOYEES
(
  EmpID INT,
  Ename VARCHAR(50),
  Dept VARCHAR(10),
  Salary INT,
  ManagerID INT
  );

  INSERT INTO EMPLOYEES (EmpID,Ename,Dept,Salary,ManagerID) Values
  (1, 'Arun', 'IT', 35000, 101),
(2, 'Bala', 'HR', 25000, 102),
(3, 'Kumar', 'IT', 40000, 101),
(4, 'Priya', 'Finance', 30000, 103),
(5, 'Ravi', 'HR', 28000, 102),
(6, 'Divya', 'IT', 45000, 101),
(7, 'Mani', 'Sales', 22000, 104),
(8, 'Karthik', 'Finance', 38000, 103),
(9, 'Suresh', 'Sales', 26000, 104),
(10, 'Meena', 'IT', 50000, 101),
(11, 'Ajay', 'HR', 32000, 102),
(12, 'Ram', 'Finance', 42000, 103),
(13, 'Vijay', 'Sales', 29000, 104),
(14, 'Anu', 'IT', 36000, 101),
(15, 'Hari', 'HR', 27000, 102),
(16, 'Nisha', 'Finance', 33000, 103),
(17, 'Gokul', 'Sales', 31000, 104),
(18, 'Deepa', 'IT', 48000, 101),
(19, 'Mohan', 'HR', 29000, 102),
(20, 'Swetha', 'Finance', 37000, 103),
(21, 'Dinesh', 'Sales', 34000, 104),
(22, 'Priya', 'IT', 39000, 101),
(23, 'Sanjay', 'HR', 26000, 102),
(24, 'Lakshmi', 'Finance', 44000, 103),
(25, 'Surya', 'Sales', 28000, 104),
(26, 'Naveen', 'IT', 41000, 101),
(27, 'Kavya', 'HR', 31000, 102),
(28, 'Rahul', 'Finance', 35000, 103),
(29, 'Sathish', 'Sales', 30000, 104),
(30, 'Monisha', 'IT', 46000, 101),
(31, 'Praveen', 'HR', 33000, 102),
(32, 'Keerthi', 'Finance', 39000, 103),
(33, 'Vimal', 'Sales', 25000, 104),
(34, 'Abinaya', 'IT', 52000, 101),
(35, 'Siva', 'HR', 28000, 102),
(36, 'Harini', 'Finance', 36000, 103),
(37, 'Lokesh', 'Sales', 32000, 104),
(38, 'Anitha', 'IT', 43000, 101),
(39, 'Ganesh', 'HR', 30000, 102),
(40, 'Pavithra', 'Finance', 40000, 103),
(41, 'Dharun', 'Sales', 27000, 104),
(42, 'Varun', 'IT', 47000, 101),
(43, 'Rekha', 'HR', 34000, 102),
(44, 'Mahesh', 'Finance', 31000, 103),
(45, 'Sanjana', 'Sales', 35000, 104),
(46, 'Ramesh', 'IT', 38000, 101),
(47, 'Janani', 'HR', 29000, 102),
(48, 'Sridhar', 'Finance', 45000, 103),
(49, 'Yuvan', 'Sales', 33000, 104),
(50, 'Akila', 'IT', 55000, 101);

SELECT * FROM EMPLOYEES;

SELECT Dept,COUNT(*) AS TotalEmployees FROM Employees
GROUP BY Dept;

