USE BikeServiceDB;   -- the name from Step 1
GO

CREATE TABLE userdata (
    id        INT IDENTITY(1,1) PRIMARY KEY,
    name      NVARCHAR(100) NOT NULL,
    email     NVARCHAR(100) NOT NULL,
    password  NVARCHAR(200) NOT NULL
);
GO
select * from userdata;