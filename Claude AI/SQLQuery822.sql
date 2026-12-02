USE master;
GO
IF DB_ID('BikeServiceDB') IS NOT NULL
BEGIN
    DROP DATABASE BikeServiceDB;
END
GO
CREATE DATABASE BikeServiceDB;
GO
USE BikeServiceDB;
GO

-- ---------------------------------------------------------------------
-- 1. MASTER TABLES
-- ---------------------------------------------------------------------
CREATE TABLE dbo.customers (
    customer_id   INT IDENTITY(1,1) PRIMARY KEY,
    full_name     NVARCHAR(100) NOT NULL,
    phone         VARCHAR(20)   NOT NULL,
    email         VARCHAR(100)  NULL,
    address       NVARCHAR(255) NULL,
    created_at    DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
     UNIQUE (phone)
);

CREATE TABLE dbo.bikes (
    bike_id       INT IDENTITY(1,1) PRIMARY KEY,
    customer_id   INT NOT NULL,
    reg_number    VARCHAR(20) NOT NULL,
    make          NVARCHAR(50) NOT NULL,
    model         NVARCHAR(50) NOT NULL,
    year_made     SMALLINT NULL,
    engine_no     VARCHAR(30) NULL,
    chassis_no    VARCHAR(30) NULL,
    created_at    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
     UNIQUE (reg_number),
     FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id)
);

CREATE TABLE dbo.mechanics (
    mechanic_id   INT IDENTITY(1,1) PRIMARY KEY,
    full_name     NVARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NULL,
    is_active     BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.service_types (         -- labour / service catalogue
    service_id    INT IDENTITY(1,1) PRIMARY KEY,
    service_name  NVARCHAR(100) NOT NULL,
    description   NVARCHAR(255) NULL,
    default_price DECIMAL(10,2) NOT NULL CHECK (default_price >= 0),
    tax_percent   DECIMAL(5,2)  NOT NULL DEFAULT 0,
    is_active     BIT NOT NULL DEFAULT 1,
    CONSTRAINT uq_service_name UNIQUE (service_name)
);

CREATE TABLE dbo.suppliers (
    supplier_id   INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name NVARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NULL,
    address       NVARCHAR(255) NULL
);

CREATE TABLE dbo.parts (                 -- spare parts / inventory
    part_id        INT IDENTITY(1,1) PRIMARY KEY,
    part_code      VARCHAR(30) NOT NULL,
    part_name      NVARCHAR(100) NOT NULL,
    supplier_id    INT NULL,
    cost_price     DECIMAL(10,2) NOT NULL DEFAULT 0,
    selling_price  DECIMAL(10,2) NOT NULL CHECK (selling_price >= 0),
    tax_percent    DECIMAL(5,2)  NOT NULL DEFAULT 0,
    stock_qty      INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    reorder_level  INT NOT NULL DEFAULT 5,
    is_active      BIT NOT NULL DEFAULT 1,
    CONSTRAINT uq_part_code UNIQUE (part_code),
    CONSTRAINT fk_part_supplier FOREIGN KEY (supplier_id) REFERENCES dbo.suppliers(supplier_id)
);

-- ---------------------------------------------------------------------
-- 2. JOB CARD (service order)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.job_cards (
    job_card_id    INT IDENTITY(1,1) PRIMARY KEY,
    job_card_no    VARCHAR(20) NOT NULL,
    customer_id    INT NOT NULL,
    bike_id        INT NOT NULL,
    mechanic_id    INT NULL,
    received_date  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    delivery_date  DATETIME2 NULL,
    odometer_km    INT NULL,
    complaints     NVARCHAR(MAX) NULL,
    status         VARCHAR(15) NOT NULL DEFAULT 'OPEN',
    created_at     DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT uq_job_card_no UNIQUE (job_card_no),
    CONSTRAINT ck_job_status CHECK (status IN ('OPEN','IN_PROGRESS','COMPLETED','INVOICED','CANCELLED')),
    CONSTRAINT fk_jc_customer FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id),
    CONSTRAINT fk_jc_bike     FOREIGN KEY (bike_id)     REFERENCES dbo.bikes(bike_id),
    CONSTRAINT fk_jc_mechanic FOREIGN KEY (mechanic_id) REFERENCES dbo.mechanics(mechanic_id)
);
CREATE INDEX idx_job_status ON dbo.job_cards(status);

CREATE TABLE dbo.job_card_services (
    jcs_id        INT IDENTITY(1,1) PRIMARY KEY,
    job_card_id   INT NOT NULL,
    service_id    INT NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    tax_percent   DECIMAL(5,2)  NOT NULL DEFAULT 0,
    remarks       NVARCHAR(255) NULL,
    CONSTRAINT fk_jcs_job     FOREIGN KEY (job_card_id) REFERENCES dbo.job_cards(job_card_id) ON DELETE CASCADE,
    CONSTRAINT fk_jcs_service FOREIGN KEY (service_id)  REFERENCES dbo.service_types(service_id)
);

CREATE TABLE dbo.job_card_parts (
    jcp_id        INT IDENTITY(1,1) PRIMARY KEY,
    job_card_id   INT NOT NULL,
    part_id       INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10,2) NOT NULL,
    tax_percent   DECIMAL(5,2)  NOT NULL DEFAULT 0,
    line_total    AS (quantity * unit_price) PERSISTED,
    CONSTRAINT fk_jcp_job  FOREIGN KEY (job_card_id) REFERENCES dbo.job_cards(job_card_id) ON DELETE CASCADE,
    CONSTRAINT fk_jcp_part FOREIGN KEY (part_id)     REFERENCES dbo.parts(part_id)
);

-- ---------------------------------------------------------------------
-- 3. BILLING
-- ---------------------------------------------------------------------
CREATE SEQUENCE dbo.seq_invoice_no AS INT START WITH 1 INCREMENT BY 1;
GO

CREATE TABLE dbo.invoices (
    invoice_id      INT IDENTITY(1,1) PRIMARY KEY,
    invoice_no      VARCHAR(30) NOT NULL,
    job_card_id     INT NOT NULL,
    customer_id     INT NOT NULL,
    invoice_date    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    subtotal        DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    tax_amount      DECIMAL(12,2) NOT NULL DEFAULT 0,
    grand_total     DECIMAL(12,2) NOT NULL DEFAULT 0,
    amount_paid     DECIMAL(12,2) NOT NULL DEFAULT 0,
    payment_status  VARCHAR(10)   NOT NULL DEFAULT 'UNPAID',
    notes           NVARCHAR(255) NULL,
    CONSTRAINT uq_invoice_no  UNIQUE (invoice_no),
    CONSTRAINT uq_invoice_job UNIQUE (job_card_id),          -- one invoice per job card
    CONSTRAINT ck_pay_status  CHECK (payment_status IN ('UNPAID','PARTIAL','PAID')),
    CONSTRAINT fk_inv_job      FOREIGN KEY (job_card_id) REFERENCES dbo.job_cards(job_card_id),
    CONSTRAINT fk_inv_customer FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id)
);
CREATE INDEX idx_invoice_date ON dbo.invoices(invoice_date);

CREATE TABLE dbo.invoice_items (          -- snapshot of services & parts at billing time
    item_id      INT IDENTITY(1,1) PRIMARY KEY,
    invoice_id   INT NOT NULL,
    item_type    VARCHAR(10) NOT NULL CHECK (item_type IN ('SERVICE','PART')),
    ref_id       INT NOT NULL,            -- service_id or part_id
    description  NVARCHAR(150) NOT NULL,
    quantity     INT NOT NULL DEFAULT 1,
    unit_price   DECIMAL(10,2) NOT NULL,
    tax_percent  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    line_amount  DECIMAL(12,2) NOT NULL,  -- qty * unit_price (before tax)
    tax_amount   DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_ii_invoice FOREIGN KEY (invoice_id) REFERENCES dbo.invoices(invoice_id) ON DELETE CASCADE
);

CREATE TABLE dbo.payments (
    payment_id    INT IDENTITY(1,1) PRIMARY KEY,
    invoice_id    INT NOT NULL,
    payment_date  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    amount        DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    method        VARCHAR(15) NOT NULL
                  CHECK (method IN ('CASH','CARD','UPI','BANK_TRANSFER','EWALLET')),
    reference_no  VARCHAR(50) NULL,
    CONSTRAINT fk_pay_invoice FOREIGN KEY (invoice_id) REFERENCES dbo.invoices(invoice_id)
);
GO

-- ---------------------------------------------------------------------
-- 7. SAMPLE DATA
-- ---------------------------------------------------------------------
INSERT INTO dbo.customers (full_name, phone, email, address) VALUES
 (N'Ahmad Razak', '0123456789', 'ahmad@example.com', N'Ampang, Kuala Lumpur'),
 (N'Lim Wei Jie', '0198765432', 'lim@example.com',   N'Cheras, Kuala Lumpur');

INSERT INTO dbo.bikes (customer_id, reg_number, make, model, year_made) VALUES
 (1, 'WXY1234', 'Honda',  'CB150R', 2021),
 (2, 'VAB5678', 'Yamaha', 'Y15ZR',  2020);

INSERT INTO dbo.mechanics (full_name, phone) VALUES (N'Kumar', '0111111111'), (N'Faizal', '0122222222');

INSERT INTO dbo.service_types (service_name, description, default_price, tax_percent) VALUES
 (N'General Service',  N'Full check-up & tuning',          80.00, 0),
 (N'Oil Change',       N'Engine oil replacement labour',   20.00, 0),
 (N'Chain Adjustment', N'Clean, lube & adjust chain',      15.00, 0),
 (N'Brake Service',    N'Brake inspection & adjustment',   30.00, 0);

INSERT INTO dbo.suppliers (supplier_name, phone) VALUES (N'Moto Parts Sdn Bhd', '0333333333');

INSERT INTO dbo.parts (part_code, part_name, supplier_id, cost_price, selling_price, tax_percent, stock_qty, reorder_level) VALUES
 ('OIL-10W40', N'Engine Oil 10W40 (1L)', 1, 25.00, 38.00, 0, 40, 10),
 ('FLT-OIL01', N'Oil Filter',            1,  8.00, 15.00, 0, 25, 5),
 ('BRK-PAD-F', N'Front Brake Pads',      1, 30.00, 55.00, 0, 12, 4),
 ('SPK-PLUG1', N'Spark Plug',            1,  7.00, 14.00, 0, 30, 8);
GO

-- Example: job card -> services + parts -> invoice -> payment
INSERT INTO dbo.job_cards (job_card_no, customer_id, bike_id, mechanic_id, odometer_km, complaints, status)
VALUES ('JC-000001', 1, 1, 1, 15200, N'Engine noise, due for service', 'COMPLETED');

INSERT INTO dbo.job_card_services (job_card_id, service_id, unit_price, tax_percent)
SELECT 1, service_id, default_price, tax_percent
  FROM dbo.service_types
 WHERE service_name IN (N'General Service', N'Oil Change');

INSERT INTO dbo.job_card_parts (job_card_id, part_id, quantity, unit_price, tax_percent)
SELECT 1, part_id, 1, selling_price, tax_percent
  FROM dbo.parts
 WHERE part_code IN ('OIL-10W40', 'FLT-OIL01', 'SPK-PLUG1');




-- ---------------------------------------------------------------------
-- 8. USEFUL REPORT QUERIES
-- ---------------------------------------------------------------------
-- Outstanding invoices
-- SELECT * FROM dbo.vw_invoice_summary WHERE payment_status <> 'PAID';

-- Daily sales
-- SELECT CAST(invoice_date AS DATE) AS sale_day, COUNT(*) AS invoices, SUM(grand_total) AS sales
--   FROM dbo.invoices GROUP BY CAST(invoice_date AS DATE) ORDER BY sale_day DESC;

-- Service history of a bike
-- SELECT j.job_card_no, j.received_date, j.odometer_km, j.status
--   FROM dbo.job_cards j JOIN dbo.bikes b ON b.bike_id = j.bike_id
--  WHERE b.reg_number = 'WXY1234' ORDER BY j.received_date DESC;

-- Low stock alert
-- SELECT * FROM dbo.vw_low_stock;

-- Print-ready invoice lines
-- SELECT description, quantity, unit_price, line_amount, tax_amount
--   FROM dbo.invoice_items WHERE invoice_id = 1;