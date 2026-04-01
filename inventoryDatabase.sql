--  INVENTORY MANAGEMENT SYSTEM

CREATE DATABASE IF NOT EXISTS inventory_db;
USE inventory_db;

-- SECTION 1: CREATE TABLES

CREATE TABLE users (
    id            INT          NOT NULL AUTO_INCREMENT,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('admin', 'user') NOT NULL DEFAULT 'user',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);


CREATE TABLE categories (
    id          INT          NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);


CREATE TABLE items (
    id             INT            NOT NULL AUTO_INCREMENT,
    name           VARCHAR(150)   NOT NULL,
    price          DECIMAL(10, 2) NOT NULL,
    size           ENUM('small', 'medium', 'large') NOT NULL,
    description    TEXT,
    stock_quantity INT            NOT NULL DEFAULT 0,
    category_id    INT            NOT NULL,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (category_id) REFERENCES categories(id)
        ON DELETE RESTRICT ON UPDATE CASCADE 
);


CREATE TABLE orders (
    id         INT  NOT NULL AUTO_INCREMENT,
    user_id    INT  NOT NULL,
    status     ENUM('pending', 'approved', 'disapproved') NOT NULL DEFAULT 'pending',
    notes      TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE order_items (
    id         INT            NOT NULL AUTO_INCREMENT,
    order_id   INT            NOT NULL,
    item_id    INT            NOT NULL,
    quantity   INT            NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (order_id) REFERENCES orders(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- SECTION 2: INSERT RECORDS

INSERT INTO users (name, email, password_hash, role) VALUES
    ('Amara Obi',     'amara@companyX.com',  'hashed_pw_1', 'admin'),
    ('Chidi Eze',     'chidi@companyX.com',  'hashed_pw_2', 'admin'),
    ('Fatima Bello',  'fatima@gmail.com',    'hashed_pw_3', 'user'),
    ('Emeka Nwosu',   'emeka@gmail.com',     'hashed_pw_4', 'user'),
    ('Ngozi Adeyemi', 'ngozi@gmail.com',     'hashed_pw_5', 'user');


INSERT INTO categories (name, description) VALUES
    ('Electronics',  'Gadgets, devices, and electronic accessories'),
    ('Stationery',   'Office and school supplies'),
    ('Furniture',    'Office and home furniture'),
    ('Clothing',     'Uniforms and branded apparel'),
    ('Consumables',  'Food, drinks, and everyday use items');


INSERT INTO items (name, price, size, description, stock_quantity, category_id) VALUES
    ('Wireless Mouse',        5500.00,  'small',  'Ergonomic 2.4GHz wireless mouse',          40,  1),
    ('USB-C Hub',            12000.00,  'small',  '7-in-1 USB-C hub with HDMI and SD slots',  20,  1),
    ('HP LaserJet Printer',  95000.00,  'large',  'Monochrome laser printer for office use',   5,  1),
    ('A4 Printing Paper',     2800.00,  'medium', 'Ream of 500 sheets, 80gsm',               100,  2),
    ('Stapler Set',           1500.00,  'small',  'Heavy-duty stapler with 1000 staples',     60,  2),
    ('Office Chair',         45000.00,  'large',  'Adjustable lumbar support swivel chair',   15,  3),
    ('Standing Desk',       120000.00,  'large',  'Height-adjustable desk, 1.5m wide',         8,  3),
    ('Company Polo Shirt',    8500.00,  'medium', 'Branded polo in navy blue',                50,  4),
    ('Branded Pen',            350.00,  'small',  'Company-branded ballpoint pen',           200,  4),
    ('Bottled Water (Crate)', 2200.00,  'medium', 'Crate of 12 x 75cl bottles',              30,  5);


INSERT INTO orders (user_id, status, notes) VALUES
    (3, 'approved',    'Needed for the new project team'),
    (4, 'pending',     'Request for Q4 restocking'),
    (5, 'disapproved', 'Exceeds monthly budget allocation'),
    (3, 'pending',     NULL),
    (4, 'approved',    'Approved by admin Amara');

INSERT INTO order_items (order_id, item_id, quantity, unit_price) VALUES
    (1, 1,  2,  5500.00),
    (1, 4,  5,  2800.00),
    (2, 6,  3, 45000.00),
    (2, 7,  1, 120000.00),
    (3, 3,  2, 95000.00),
    (4, 9, 10,   350.00),
    (4, 8,  4,  8500.00),
    (5, 10, 3,  2200.00),
    (5, 2,  2, 12000.00);

-- SECTION 3: SELECT RECORDS FROM TWO TABLES

-- All items with their category name, size, price, and stock
SELECT
    i.id,
    i.name           AS item_name,
    i.price,
    i.size,
    i.stock_quantity,
    c.name           AS category
FROM items i
JOIN categories c ON i.category_id = c.id;


-- All orders with the name and email of the user who placed them
SELECT
    o.id         AS order_id,
    u.name       AS customer,
    u.email,
    o.status,
    o.created_at
FROM orders o
JOIN users u ON o.user_id = u.id;

-- SECTION 4: UPDATE RECORDS

-- Admin approves order 2
UPDATE orders
SET status = 'approved'
WHERE id = 2;

-- Update price and stock for item 1 (Wireless Mouse)
UPDATE items
SET price = 6000.00, stock_quantity = 35
WHERE id = 1;

-- Promote user 5 (Ngozi) to admin
UPDATE users
SET role = 'admin'
WHERE id = 5;

-- Update category 3 (Furniture) description
UPDATE categories
SET description = 'Office furniture, chairs, desks, and shelving units'
WHERE id = 3;

-- SECTION 5: DELETE RECORDS

-- Remove item 9 (Branded Pen) from order 4 only
DELETE FROM order_items
WHERE order_id = 4 AND item_id = 9;

-- Delete order 3 entirely (cascades to order_items automatically)
DELETE FROM orders
WHERE id = 3;

-- Delete item 5 only if it has zero stock
DELETE FROM items
WHERE id = 5 AND stock_quantity = 0;

-- Delete user 5 (cascades to their orders and order_items automatically)
DELETE FROM users
WHERE id = 5;

-- SECTION 6: JOIN QUERIES

-- Full order details: customer, order status, item, category,
-- size, quantity, unit price, and line total
SELECT
    u.name                         AS customer,
    o.id                           AS order_id,
    o.status,
    i.name                         AS item,
    c.name                         AS category,
    i.size,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price    AS line_total,
    o.created_at
FROM orders o
JOIN users       u  ON o.user_id     = u.id
JOIN order_items oi ON oi.order_id   = o.id
JOIN items       i  ON oi.item_id    = i.id
JOIN categories  c  ON i.category_id = c.id
ORDER BY o.id, i.name;


-- Total spent per user on approved orders
SELECT
    u.name,
    u.email,
    COUNT(DISTINCT o.id)             AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM users u
JOIN orders      o  ON o.user_id   = u.id
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status = 'approved'
GROUP BY u.id, u.name, u.email
ORDER BY total_spent DESC;

SELECT
    i.id,
    i.name,
    c.name           AS category,
    i.stock_quantity
FROM items i
JOIN  categories  c  ON i.category_id = c.id
LEFT JOIN order_items oi ON oi.item_id = i.id
WHERE oi.id IS NULL;  -- NULL means no matching row in order_items = never ordered


-- All pending orders with full item and category breakdown
SELECT
    o.id         AS order_id,
    u.name       AS requested_by,
    i.name       AS item,
    i.size,
    c.name       AS category,
    oi.quantity,
    oi.unit_price
FROM orders o
JOIN users       u  ON o.user_id     = u.id
JOIN order_items oi ON oi.order_id   = o.id
JOIN items       i  ON oi.item_id    = i.id
JOIN categories  c  ON i.category_id = c.id
WHERE o.status = 'pending'
ORDER BY o.created_at;