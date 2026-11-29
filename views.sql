-- VIEWS: E-commerce Sales and Inventory Tracking (MySQL 8.0+)
-- Three reusable views that turn the project's one-off analytical queries into
-- reporting objects the business can query directly, without re-writing the joins.
-- Run after schema.sql:  mysql -u <user> -p ecommerce < views.sql

-- 1. vw_monthly_sales_summary
--    One row per month: orders, units, revenue and gross profit for shipped orders.
--    Powers the monthly sales report (replaces re-running analysis query 3 each time).
CREATE OR REPLACE VIEW vw_monthly_sales_summary AS
SELECT
    DATE_FORMAT(O.order_date, '%Y-%m') AS sales_month,
    COUNT(DISTINCT O.order_id) AS total_orders,
    SUM(OI.quantity) AS total_units_sold,
    SUM(OI.quantity * OI.unit_price_paid) AS total_revenue,
    SUM(OI.quantity * (OI.unit_price_paid - P.cost)) AS total_gross_profit
FROM Orders O
JOIN Order_Items OI ON O.order_id = OI.order_id
JOIN Products P ON OI.product_id = P.product_id
WHERE O.order_status = 'Shipped'
GROUP BY DATE_FORMAT(O.order_date, '%Y-%m');

-- 2. vw_low_stock_alert
--    Products below the 50-unit reorder threshold, with units sold in the last
--    30 days, supplier, and days since the last restock.
--    Powers the daily reorder / stockout-risk report (replaces analysis query 2).
CREATE OR REPLACE VIEW vw_low_stock_alert AS
SELECT
    P.product_id,
    P.name AS product_name,
    P.category,
    I.stock_level AS current_stock,
    S.name AS supplier_name,
    COALESCE(SUM(OI.quantity), 0) AS units_sold_last_30_days,
    I.last_restock_date,
    DATEDIFF(CURDATE(), I.last_restock_date) AS days_since_restock
FROM Products P
JOIN Inventory I ON P.product_id = I.product_id
LEFT JOIN Suppliers S ON I.supplier_id = S.supplier_id
LEFT JOIN Order_Items OI ON P.product_id = OI.product_id
    AND OI.order_id IN (
        SELECT order_id
        FROM Orders
        WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    )
GROUP BY P.product_id, P.name, P.category, I.stock_level, S.name, I.last_restock_date
HAVING I.stock_level < 50;

-- 3. vw_customer_lifetime_value
--    Lifetime value per customer: orders, revenue, gross profit, last order date.
--    Powers customer-segmentation reporting (replaces re-running analysis query 1).
CREATE OR REPLACE VIEW vw_customer_lifetime_value AS
SELECT
    C.customer_id,
    CONCAT(C.first_name, ' ', C.last_name) AS customer_name,
    C.customer_segment,
    COUNT(DISTINCT O.order_id) AS total_orders,
    SUM(OI.quantity * OI.unit_price_paid) AS lifetime_revenue,
    SUM(OI.quantity * (OI.unit_price_paid - P.cost)) AS lifetime_gross_profit,
    MAX(O.order_date) AS last_order_date
FROM Customers C
JOIN Orders O ON C.customer_id = O.customer_id
JOIN Order_Items OI ON O.order_id = OI.order_id
JOIN Products P ON OI.product_id = P.product_id
WHERE O.order_status = 'Shipped'
GROUP BY C.customer_id, C.first_name, C.last_name, C.customer_segment;
