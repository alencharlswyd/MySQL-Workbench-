SET SQL_SAFE_UPDATES = 0;

-- ============================================================
-- shop_analytics : practice database for data analyst study
-- Requires MySQL 8.0+ (uses recursive CTEs)
-- Run the whole file once. Re-running rebuilds everything.
-- ============================================================

DROP DATABASE IF EXISTS shop_analytics;
CREATE DATABASE shop_analytics;
USE shop_analytics;

SET SESSION cte_max_recursion_depth = 5000;

-- ------------------------------------------------------------
-- 1. TABLES
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    product_id   INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id  INT NOT NULL,
    price        DECIMAL(10,2) NOT NULL,
    cost         DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    email       VARCHAR(100),
    city        VARCHAR(50),
    country     VARCHAR(50),
    signup_date DATE
);

CREATE TABLE orders (
    order_id       INT PRIMARY KEY AUTO_INCREMENT,
    customer_id    INT NOT NULL,
    order_date     DATE NOT NULL,
    status         VARCHAR(20) NOT NULL,
    payment_method VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ------------------------------------------------------------
-- 2. DATA
-- ------------------------------------------------------------
INSERT INTO categories (category_name) VALUES
('Electronics'), ('Clothing'), ('Home & Kitchen'), ('Books'), ('Sports');

INSERT INTO products (product_name, category_id, price, cost) VALUES
('Wireless Earbuds',      1, 2499.00, 1400.00),
('Smart Watch',           1, 5999.00, 3800.00),
('Bluetooth Speaker',     1, 1999.00, 1100.00),
('Cotton T-Shirt',        2,  599.00,  250.00),
('Denim Jeans',           2, 1499.00,  700.00),
('Running Jacket',        2, 2299.00, 1100.00),
('Mixer Grinder',         3, 3499.00, 2100.00),
('Non-stick Cookware Set',3, 2799.00, 1500.00),
('SQL for Beginners',     4,  499.00,  200.00),
('Data Analysis Handbook',4,  699.00,  300.00),
('Yoga Mat',              5,  899.00,  400.00),
('Cricket Bat',           5, 1899.00,  950.00);

-- 300 customers, randomly generated
INSERT INTO customers (first_name, last_name, email, city, country, signup_date)
WITH RECURSIVE n AS (
    SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 300
)
SELECT
    ELT(1 + FLOOR(RAND() * 10), 'Aarav','Vivaan','Diya','Ananya','Rohan','Priya','Karthik','Meera','Arjun','Sneha'),
    ELT(1 + FLOOR(RAND() * 8),  'Sharma','Reddy','Iyer','Patel','Nair','Gupta','Singh','Kumar'),
    CONCAT('user', i, '@example.com'),
    ELT(1 + FLOOR(RAND() * 6),  'Bengaluru','Mumbai','Delhi','Chennai','Hyderabad','Pune'),
    'India',
    DATE_ADD('2023-01-01', INTERVAL FLOOR(RAND() * 700) DAY)
FROM n;

-- 2000 orders across 2024-2025
INSERT INTO orders (customer_id, order_date, status, payment_method)
WITH RECURSIVE n AS (
    SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 2000
)
SELECT
    1 + FLOOR(RAND() * 300),
    DATE_ADD('2024-01-01', INTERVAL FLOOR(RAND() * 730) DAY),
    ELT(1 + FLOOR(RAND() * 10), 'Completed','Completed','Completed','Completed','Completed',
                                'Completed','Completed','Cancelled','Returned','Pending'),
    ELT(1 + FLOOR(RAND() * 4), 'UPI','Credit Card','Debit Card','COD')
FROM n;

-- 1 to 3 items per order
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT o.order_id,
       1 + FLOOR(RAND() * 12),
       1 + FLOOR(RAND() * 3),
       0
FROM orders o
JOIN (SELECT 1 AS k UNION SELECT 2 UNION SELECT 3) k
WHERE k.k = 1 OR RAND() < 0.5;

UPDATE order_items oi
JOIN products p ON p.product_id = oi.product_id
SET oi.unit_price = p.price;

-- Deliberately messy data (real data is never clean)
UPDATE customers SET city  = NULL WHERE customer_id % 25 = 0;
UPDATE customers SET email = NULL WHERE customer_id % 40 = 0;

-- ------------------------------------------------------------
-- 3. QUICK CHECK
-- ------------------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;
USE shop_analytics;
SELECT COUNT(*) FROM customers;    -- expect 300
SELECT COUNT(*) FROM orders;       -- expect 2000
SELECT * FROM order_items LIMIT 5; -- unit_price should NOT be 0
SELECT city FROM customers LIMIT 10;
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city
ORDER BY customer_count DESC;
SELECT p.product_name,
       SUM(oi.quantity) AS total_quantity
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC;
SELECT payment_method, COUNT(*) AS orders_count
FROM orders
GROUP BY payment_method
ORDER BY orders_count DESC;
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 8
ORDER BY order_count DESC;