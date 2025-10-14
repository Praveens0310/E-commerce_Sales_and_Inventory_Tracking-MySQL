-- DATA INSERTS FOR MYSQL E-COMMERCE PROJECT

-- Customers
INSERT INTO Customers (first_name, last_name, email, registration_date, customer_segment) VALUES
('Jordan', 'Lee', 'jordan.lee@example.com', '2024-05-01', 'Retail'),       -- 1
('Taylor', 'Swift', 'taylor.s@example.com', '2024-05-15', 'VIP'),          -- 2
('Alex', 'Chen', 'alex.c@example.com', '2024-06-01', 'Retail'),            -- 3
('Maria', 'Gomez', 'maria.g@example.com', '2024-06-20', 'Wholesale');      -- 4

-- Suppliers
INSERT INTO Suppliers (name, contact_email) VALUES
('Global Supply Co.', 'supply@global.com'),      -- 1
('Local Goods Inc.', 'contact@localgoods.com');  -- 2

-- Products (Price - Cost = Profit Margin)
INSERT INTO Products (name, category, price, cost) VALUES
('Wireless Mouse Pro', 'Electronics', 50.00, 20.00),   -- 1
('Organic Coffee Beans', 'Food & Beverage', 15.00, 5.00), -- 2
('Ergonomic Chair', 'Furniture', 350.00, 150.00),       -- 3
('Cotton T-Shirt', 'Apparel', 25.00, 10.00);            -- 4

-- Inventory
INSERT INTO Inventory (product_id, supplier_id, stock_level, last_restock_date) VALUES
(1, 1, 150, '2024-07-01'), -- Mouse (High Stock)
(2, 2, 30, '2024-07-10'),  -- Coffee (Low Stock)
(3, 1, 50, '2024-06-25'),  -- Chair (Medium Stock)
(4, 2, 200, '2024-07-05'); -- T-Shirt (High Stock)

-- Orders (Using July 2024 dates for analysis)
INSERT INTO Orders (customer_id, order_date, shipping_cost, order_status) VALUES
(1, '2024-07-01 10:00:00', 5.00, 'Shipped'),     -- 1: Jordan
(2, '2024-07-05 14:30:00', 0.00, 'Shipped'),     -- 2: Taylor (VIP free shipping)
(3, '2024-07-10 09:00:00', 5.00, 'Shipped'),     -- 3: Alex
(4, '2024-08-01 11:00:00', 15.00, 'Pending'),    -- 4: Maria (Next month purchase)
(2, '2024-07-20 16:00:00', 0.00, 'Shipped');     -- 5: Taylor second purchase

-- Order_Items
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price_paid) VALUES
(1, 1, 2, 50.00), (1, 4, 1, 25.00),   -- Order 1: Mouse, T-Shirt
(2, 3, 1, 350.00),                    -- Order 2: Chair
(3, 2, 5, 15.00),                     -- Order 3: Coffee Beans
(4, 1, 10, 45.00), (4, 4, 5, 20.00),  -- Order 4: Wholesale discount
(5, 1, 1, 50.00), (5, 4, 3, 25.00);   -- Order 5: Mouse, T-Shirt
