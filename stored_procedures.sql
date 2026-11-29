-- STORED PROCEDURES: E-commerce Sales and Inventory Tracking (MySQL 8.0+)
-- Two procedures that encapsulate repeatable business operations behind parameters,
-- so application code calls one name instead of re-writing the SQL each time.
-- Run after schema.sql:  mysql -u <user> -p ecommerce < stored_procedures.sql

DELIMITER //

-- 1. sp_get_sales_by_period
--    Sales summary for a date range, optionally filtered to one product category.
--    Pass NULL as p_category for all categories.
--    Example: CALL sp_get_sales_by_period('2024-07-01', '2024-07-31', 'Electronics');
--             CALL sp_get_sales_by_period('2024-07-01', '2024-07-31', NULL);
CREATE PROCEDURE sp_get_sales_by_period(
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_category VARCHAR(100)
)
BEGIN
    SELECT
        P.category,
        COUNT(DISTINCT O.order_id) AS total_orders,
        SUM(OI.quantity) AS total_units_sold,
        SUM(OI.quantity * OI.unit_price_paid) AS total_revenue,
        SUM(OI.quantity * (OI.unit_price_paid - P.cost)) AS total_gross_profit
    FROM Orders O
    JOIN Order_Items OI ON O.order_id = OI.order_id
    JOIN Products P ON OI.product_id = P.product_id
    WHERE O.order_status = 'Shipped'
      AND DATE(O.order_date) BETWEEN p_start_date AND p_end_date
      AND (p_category IS NULL OR P.category = p_category)
    GROUP BY P.category
    ORDER BY total_revenue DESC;
END //

-- 2. sp_restock_product
--    Records a restock: adds quantity to a product's stock, stamps the restock
--    date, optionally switches the supplier, and returns the new stock level.
--    Runs as a single transaction: any error rolls the whole update back.
--    Example: CALL sp_restock_product(2, 100, 2, @new_stock);
--             SELECT @new_stock;
CREATE PROCEDURE sp_restock_product(
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_supplier_id INT,
    OUT p_new_stock INT
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Restock quantity must be greater than 0';
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM Inventory
    WHERE product_id = p_product_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product not found in inventory';
    END IF;

    START TRANSACTION;

    UPDATE Inventory
    SET stock_level = stock_level + p_quantity,
        last_restock_date = CURDATE(),
        supplier_id = COALESCE(p_supplier_id, supplier_id)
    WHERE product_id = p_product_id;

    SELECT stock_level INTO p_new_stock
    FROM Inventory
    WHERE product_id = p_product_id;

    COMMIT;
END //

DELIMITER ;
