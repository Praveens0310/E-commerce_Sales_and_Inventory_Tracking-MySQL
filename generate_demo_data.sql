-- DATA GENERATION for the EXPLAIN tuning demo (TUNING.md)
-- The sample data shipped with the project is tiny (5 orders, 8 order items),
-- so a full table scan and an indexed lookup look identical in EXPLAIN.
-- This script grows the database to a realistic size (204 customers, 104 products,
-- 5,005 orders, ~20,000 order items) so the before/after EXPLAIN comparison is real.
-- It only ADDS rows; it never changes the shipped sample data.
-- Run after schema.sql + data_inserts.sql:
--   mysql -u <user> -p ecommerce < generate_demo_data.sql

USE ecommerce;

-- The orders CTE recurses 5,000 times; MySQL's default limit is 1,000.
SET SESSION cte_max_recursion_depth = 10000;

-- 200 more customers (ids 5-204)
INSERT INTO Customers (first_name, last_name, email, registration_date, customer_segment)
WITH RECURSIVE nums(n) AS (
    SELECT 5 UNION ALL SELECT n + 1 FROM nums WHERE n < 204
)
SELECT
    CONCAT('Customer', n),
    CONCAT('Demo', n),
    CONCAT('demo.customer', n, '@example.com'),
    DATE_SUB(CURDATE(), INTERVAL (n % 400) DAY),
    ELT(1 + (n % 3), 'Retail', 'Wholesale', 'VIP')
FROM nums;

-- 100 more products (ids 5-104)
INSERT INTO Products (name, category, price, cost)
WITH RECURSIVE nums(n) AS (
    SELECT 5 UNION ALL SELECT n + 1 FROM nums WHERE n < 104
)
SELECT
    CONCAT('Demo Product ', n),
    ELT(1 + (n % 4), 'Electronics', 'Food & Beverage', 'Furniture', 'Apparel'),
    ROUND(10 + RAND() * 300, 2),
    ROUND(5 + RAND() * 120, 2)
FROM nums;

-- 5,000 more orders (ids 6-5005) spread over the last 180 days, mostly Shipped
INSERT INTO Orders (customer_id, order_date, shipping_cost, order_status)
WITH RECURSIVE nums(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM nums WHERE n < 5000
)
SELECT
    1 + FLOOR(RAND() * 204),
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 180) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
    ELT(1 + FLOOR(RAND() * 3), 0.00, 5.00, 15.00),
    ELT(1 + FLOOR(RAND() * 10), 'Shipped', 'Shipped', 'Shipped', 'Shipped', 'Shipped',
        'Shipped', 'Shipped', 'Shipped', 'Pending', 'Cancelled')
FROM nums;

-- ~4 items per generated order (20,000 rows), each with a random product and its real price
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price_paid)
SELECT
    o.order_id,
    p.product_id,
    1 + FLOOR(RAND() * 5),
    p.price
FROM Orders o
CROSS JOIN (SELECT 1 AS i UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) items
JOIN Products p ON p.product_id = 1 + FLOOR(RAND() * 104)
WHERE o.order_id > 5;
