USE Retail_DataWarehouse;
GO

-- Drop Fact table first due to foreign key constraints, then dimensions, then staging
IF OBJECT_ID('dw.fact_sales',    'U') IS NOT NULL DROP TABLE dw.fact_sales;
IF OBJECT_ID('dw.dim_customer',  'U') IS NOT NULL DROP TABLE dw.dim_customer;
IF OBJECT_ID('dw.dim_product',   'U') IS NOT NULL DROP TABLE dw.dim_product;
IF OBJECT_ID('dw.dim_date',      'U') IS NOT NULL DROP TABLE dw.dim_date;

IF OBJECT_ID('raw.orders',    'U') IS NOT NULL DROP TABLE raw.orders;
IF OBJECT_ID('raw.products',  'U') IS NOT NULL DROP TABLE raw.products;
IF OBJECT_ID('raw.customers', 'U') IS NOT NULL DROP TABLE raw.customers;
GO

-- ============================================================
-- SECTION 1 — RAW STAGING LAYER
-- ============================================================
CREATE TABLE raw.customers
(
    customer_id     NVARCHAR(50),
    customer_name   NVARCHAR(200),
    city            NVARCHAR(100),
    email           NVARCHAR(200),
    load_timestamp  DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE raw.products
(
    product_id      NVARCHAR(50),
    product_name    NVARCHAR(200),
    category        NVARCHAR(100),
    price           NVARCHAR(50),
    load_timestamp  DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE raw.orders
(
    order_id        NVARCHAR(50),
    customer_id     NVARCHAR(50),
    product_id      NVARCHAR(50),
    quantity        NVARCHAR(50),
    order_date      NVARCHAR(50),
    load_timestamp  DATETIME2 DEFAULT SYSDATETIME()
);
GO

-- ============================================================
-- SECTION 2 — WAREHOUSE LAYER (Production Star Schema)
-- ============================================================
CREATE TABLE dw.dim_customer
(
    customer_key    INT             NOT NULL IDENTITY(1,1) PRIMARY KEY,
    customer_id     INT             NOT NULL UNIQUE,
    customer_name   NVARCHAR(200)   NOT NULL,
    city            NVARCHAR(100)   NOT NULL,
    email           NVARCHAR(200)   NULL,
    created_at      DATETIME2       NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dw.dim_product
(
    product_key     INT             NOT NULL IDENTITY(1,1) PRIMARY KEY,
    product_id      INT             NOT NULL UNIQUE,
    product_name    NVARCHAR(200)   NOT NULL,
    category        NVARCHAR(100)   NOT NULL DEFAULT 'Uncategorized',
    unit_price      DECIMAL(10,2)   NOT NULL,
    created_at      DATETIME2       NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dw.dim_date
(
    date_key        INT             NOT NULL PRIMARY KEY,
    full_date       DATE            NOT NULL UNIQUE,
    day_of_week     TINYINT         NOT NULL,
    day_name        NVARCHAR(10)    NOT NULL,
    day_of_month    TINYINT         NOT NULL,
    day_of_year     SMALLINT        NOT NULL,
    week_of_year    TINYINT         NOT NULL,
    month_number    TINYINT         NOT NULL,
    month_name      NVARCHAR(10)    NOT NULL,
    quarter_number  TINYINT         NOT NULL,
    year_number     SMALLINT        NOT NULL,
    is_weekend      BIT             NOT NULL DEFAULT 0
);

CREATE TABLE dw.fact_sales
(
    sales_key       INT             NOT NULL IDENTITY(1,1) PRIMARY KEY,
    order_id        INT             NOT NULL UNIQUE,
    customer_key    INT             NOT NULL REFERENCES dw.dim_customer(customer_key),
    product_key     INT             NOT NULL REFERENCES dw.dim_product(product_key),
    date_key        INT             NOT NULL REFERENCES dw.dim_date(date_key),
    quantity        SMALLINT        NOT NULL,
    unit_price      DECIMAL(10,2)   NOT NULL,
    total_revenue   AS (quantity * unit_price) PERSISTED,
    created_at      DATETIME2       NOT NULL DEFAULT SYSDATETIME()
);
GO

PRINT 'Staging and Warehouse structures built smoothly.';
GO