drop table customer
create table customer
(
customerID int, customername varchar (50) , AGE INT CHECK (AGE>=20));
insert into customer
values (101,'arun',21),
(102,'SELVA',24);
--cannot insert null values IN NOT NULL
--REPEATED VALUE NOT INSERT IN UNIQUE
--CONDITION  CHECK

CREATE TABLE ORDERS
(
ORDERID INT,CUSTOMERNAME VARCHAR(50),ORDERSTATUS VARCHAR(30) DEFAULT 'PENDING');
INSERT INTO ORDERS VALUES (111,'CHELLA','SUCCESS');

SELECT * FROM ORDERS