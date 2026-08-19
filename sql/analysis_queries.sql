USE Retail_DataWarehouse;
GO

-- ============================================================
-- REPORT 1: High-Level KPI Executive Summary
-- ============================================================
PRINT '--- REPORT 1: EXECUTIVE KPI SUMMARY ---';
SELECT
    COUNT(DISTINCT fs.order_id)                     AS [Total Orders],
    COUNT(DISTINCT fs.customer_key)                 AS [Unique Customers],
    SUM(fs.quantity)                                AS [Total Units Sold],
    FORMAT(SUM(fs.total_revenue),  'C')             AS [Total Revenue],
    FORMAT(AVG(fs.total_revenue),  'C')             AS [Avg Order Value]
FROM dw.fact_sales fs;
GO

-- ============================================================
-- REPORT 2: Revenue by Product Category
-- ============================================================
PRINT '--- REPORT 2: REVENUE BY PRODUCT CATEGORY ---';
SELECT
    p.category                                      AS [Category],
    COUNT(DISTINCT fs.order_id)                     AS [Orders],
    SUM(fs.quantity)                                AS [Units Sold],
    FORMAT(SUM(fs.total_revenue), 'C')              AS [Total Revenue]
FROM dw.fact_sales fs
INNER JOIN dw.dim_product p ON fs.product_key = p.product_key
GROUP BY p.category
ORDER BY SUM(fs.total_revenue) DESC;
GO

-- ============================================================
-- REPORT 3: Monthly Revenue Trend
-- ============================================================
PRINT '--- REPORT 3: MONTHLY REVENUE TREND ---';
SELECT
    d.year_number                                   AS [Year],
    d.month_number                                  AS [Month Number],
    d.month_name                                    AS [Month],
    COUNT(DISTINCT fs.order_id)                     AS [Orders],
    SUM(fs.quantity)                                AS [Units Sold],
    FORMAT(SUM(fs.total_revenue), 'C')              AS [Monthly Revenue]
FROM dw.fact_sales fs
INNER JOIN dw.dim_date d ON fs.date_key = d.date_key
GROUP BY d.year_number, d.month_number, d.month_name
ORDER BY d.year_number, d.month_number;
GO

-- ============================================================
-- REPORT 4: Top 10 Customers by Revenue
-- ============================================================
PRINT '--- REPORT 4: TOP 10 CUSTOMERS BY REVENUE ---';
SELECT TOP 10
    c.customer_id                                   AS [Customer ID],
    c.customer_name                                 AS [Customer Name],
    c.city                                          AS [City],
    COUNT(DISTINCT fs.order_id)                     AS [Orders],
    SUM(fs.quantity)                                AS [Units Bought],
    FORMAT(SUM(fs.total_revenue), 'C')              AS [Total Spend]
FROM dw.fact_sales fs
INNER JOIN dw.dim_customer c ON fs.customer_key = c.customer_key
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY SUM(fs.total_revenue) DESC;
GO

-- ============================================================
-- REPORT 5: Top 10 Best-Selling Products
-- ============================================================
PRINT '--- REPORT 5: TOP 10 BEST-SELLING PRODUCTS ---';
SELECT TOP 10
    p.product_id                                    AS [Product ID],
    p.product_name                                  AS [Product],
    p.category                                      AS [Category],
    FORMAT(p.unit_price, 'C')                       AS [Unit Price],
    COUNT(DISTINCT fs.order_id)                     AS [Times Ordered],
    SUM(fs.quantity)                                AS [Units Sold],
    FORMAT(SUM(fs.total_revenue), 'C')              AS [Total Revenue]
FROM dw.fact_sales fs
INNER JOIN dw.dim_product p ON fs.product_key = p.product_key
GROUP BY p.product_id, p.product_name, p.category, p.unit_price
ORDER BY SUM(fs.total_revenue) DESC;
GO

-- ============================================================
-- REPORT 6: Weekend vs Weekday Sales Comparison
-- ============================================================
PRINT '--- REPORT 6: WEEKEND VS WEEKDAY SALES ---';
SELECT
    CASE WHEN d.is_weekend = 1 THEN 'Weekend' ELSE 'Weekday' END  AS [Day Type],
    COUNT(DISTINCT fs.order_id)                                    AS [Orders],
    SUM(fs.quantity)                                               AS [Units Sold],
    FORMAT(SUM(fs.total_revenue), 'C')                             AS [Total Revenue],
    FORMAT(AVG(fs.total_revenue), 'C')                             AS [Avg Order Value]
FROM dw.fact_sales fs
INNER JOIN dw.dim_date d ON fs.date_key = d.date_key
GROUP BY d.is_weekend
ORDER BY d.is_weekend;
GO

PRINT 'analysis_queries.sql completed.';
GO
