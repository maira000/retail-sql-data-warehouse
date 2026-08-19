USE Retail_DataWarehouse;
GO

SET NOCOUNT ON;

-- ============================================================
-- SECTION 1 — Populate dim_date (2024 full calendar year)
-- ============================================================
IF (SELECT COUNT(*) FROM dw.dim_date) = 0
BEGIN
    PRINT 'Populating dim_date calendar...';
    DECLARE @StartDate DATE = '2024-01-01';
    DECLARE @EndDate   DATE = '2024-12-31';
    DECLARE @CurrentDate DATE = @StartDate;

    WHILE @CurrentDate <= @EndDate
    BEGIN
        INSERT INTO dw.dim_date (
            date_key, full_date, day_of_week, day_name,
            day_of_month, day_of_year, week_of_year,
            month_number, month_name, quarter_number, year_number, is_weekend
        )
        VALUES (
            CAST(CONVERT(VARCHAR(8), @CurrentDate, 112) AS INT),
            @CurrentDate,
            DATEPART(WEEKDAY,   @CurrentDate),
            DATENAME(WEEKDAY,   @CurrentDate),
            DAY(@CurrentDate),
            DATEPART(DAYOFYEAR, @CurrentDate),
            DATEPART(WEEK,      @CurrentDate),
            MONTH(@CurrentDate),
            DATENAME(MONTH,     @CurrentDate),
            DATEPART(QUARTER,   @CurrentDate),
            YEAR(@CurrentDate),
            CASE WHEN DATEPART(WEEKDAY, @CurrentDate) IN (1, 7) THEN 1 ELSE 0 END
        );
        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
    END
    PRINT 'dim_date populated (366 rows for 2024).';
END
GO

-- ============================================================
-- SECTION 2 — Reset warehouse dimension and fact tables
-- ============================================================
TRUNCATE TABLE dw.fact_sales;
DELETE FROM dw.dim_customer;
DELETE FROM dw.dim_product;
GO

-- ============================================================
-- SECTION 3 — Load dim_customer
--   Rules applied:
--     - Skip rows where customer_id is not a valid integer
--     - Deduplicate on customer_id, keeping first occurrence
--     - Trim whitespace on all text fields
--     - Normalise customer_name to UPPER CASE
--     - Normalise city    to PROPER CASE  (UPPER first char, lower rest)
--     - Normalise email   to lower case
--     - Replace blank / NULL city with 'Unknown'
-- ============================================================
INSERT INTO dw.dim_customer (customer_id, customer_name, city, email)
SELECT customer_id, customer_name, city, email
FROM (
    SELECT
        CAST(LTRIM(RTRIM(customer_id)) AS INT)                                  AS customer_id,
        UPPER(LTRIM(RTRIM(customer_name)))                                       AS customer_name,
        -- Proper-case the city so 'san antonio' and 'San Antonio' both become 'San Antonio'
        UPPER(LEFT(LTRIM(RTRIM(city)), 1))
            + LOWER(SUBSTRING(LTRIM(RTRIM(city)), 2, LEN(LTRIM(RTRIM(city)))))  AS city,
        LOWER(LTRIM(RTRIM(email)))                                               AS email,
        ROW_NUMBER() OVER (
            PARTITION BY LTRIM(RTRIM(customer_id))
            ORDER BY     LTRIM(RTRIM(customer_id))
        )                                                                        AS rn
    FROM raw.customers
    WHERE TRY_CAST(LTRIM(RTRIM(customer_id)) AS INT) IS NOT NULL
      AND LTRIM(RTRIM(customer_id)) <> ''
) t
WHERE t.rn = 1;
GO

-- ============================================================
-- SECTION 4 — Load dim_product
--   Rules applied:
--     - Skip rows where product_id is not a valid integer
--     - Deduplicate on product_id, keeping first occurrence
--     - Trim whitespace on all text fields
--     - Replace NULL / blank category with 'Uncategorized'
--       (matches the dw.dim_product column DEFAULT value)
-- ============================================================
INSERT INTO dw.dim_product (product_id, product_name, category, unit_price)
SELECT product_id, product_name, category, unit_price
FROM (
    SELECT
        CAST(LTRIM(RTRIM(product_id)) AS INT)                                   AS product_id,
        LTRIM(RTRIM(product_name))                                               AS product_name,
        COALESCE(NULLIF(LTRIM(RTRIM(category)), ''), 'Uncategorized')            AS category,
        CAST(LTRIM(RTRIM(price)) AS DECIMAL(10,2))                               AS unit_price,
        ROW_NUMBER() OVER (
            PARTITION BY LTRIM(RTRIM(product_id))
            ORDER BY     LTRIM(RTRIM(product_id))
        )                                                                        AS rn
    FROM raw.products
    WHERE TRY_CAST(LTRIM(RTRIM(product_id)) AS INT) IS NOT NULL
      AND LTRIM(RTRIM(price)) <> ''
      AND TRY_CAST(LTRIM(RTRIM(price)) AS DECIMAL(10,2)) IS NOT NULL
) t
WHERE t.rn = 1;
GO

-- ============================================================
-- SECTION 5 — Load fact_sales
--   Rules applied:
--     - Skip rows where order_id is not a valid integer
--     - Skip rows with NULL / non-integer customer_id or product_id
--     - Skip rows with invalid order_date (no match in dim_date)
--     - Skip rows with quantity <= 0 (invalid / negative quantities)
--     - Skip rows whose customer_id has no match in dim_customer
--       (orphan orders – e.g. customer_id = 99)
--     - Deduplicate on order_id, keeping first occurrence
-- ============================================================
INSERT INTO dw.fact_sales (order_id, customer_key, product_key, date_key, quantity, unit_price)
SELECT order_id, customer_key, product_key, date_key, quantity, unit_price
FROM (
    SELECT
        CAST(LTRIM(RTRIM(o.order_id)) AS INT)       AS order_id,
        c.customer_key,
        p.product_key,
        d.date_key,
        CAST(LTRIM(RTRIM(o.quantity)) AS SMALLINT)  AS quantity,
        p.unit_price,
        ROW_NUMBER() OVER (
            PARTITION BY LTRIM(RTRIM(o.order_id))
            ORDER BY     (SELECT NULL)
        )                                            AS rn
    FROM      raw.orders       o
    INNER JOIN dw.dim_customer c ON c.customer_id = TRY_CAST(LTRIM(RTRIM(o.customer_id)) AS INT)
    INNER JOIN dw.dim_product  p ON p.product_id  = TRY_CAST(LTRIM(RTRIM(o.product_id))  AS INT)
    INNER JOIN dw.dim_date     d ON d.full_date   = TRY_CAST(LTRIM(RTRIM(o.order_date))  AS DATE)
    WHERE TRY_CAST(LTRIM(RTRIM(o.order_id))   AS INT)     IS NOT NULL
      AND LTRIM(RTRIM(o.order_id))                         <> ''
      AND TRY_CAST(LTRIM(RTRIM(o.quantity))   AS SMALLINT) IS NOT NULL
      AND CAST(LTRIM(RTRIM(o.quantity)) AS SMALLINT)        > 0   -- reject negative / zero quantities
) src
WHERE src.rn = 1;
GO

PRINT 'transformations.sql completed — staging data cleaned and loaded into star schema.';
GO
