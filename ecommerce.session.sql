-- Reset everything cleanly
DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce;
USE ecommerce;

-- Customers table
CREATE TABLE customers (
    id      INT           NOT NULL AUTO_INCREMENT,
    name    VARCHAR(100)  NOT NULL,
    email   VARCHAR(150)  NOT NULL UNIQUE,
    address VARCHAR(255)  NOT NULL,
    PRIMARY KEY (id)
);

-- Orders table
CREATE TABLE orders (
    id           INT            NOT NULL AUTO_INCREMENT,
    customer_id  INT            NOT NULL,
    order_date   DATE           NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    FOREIGN KEY (customer_id) REFERENCES customers (id)
);

-- Products table
CREATE TABLE products (
    id          INT            NOT NULL AUTO_INCREMENT,
    name        VARCHAR(150)   NOT NULL,
    price       DECIMAL(10, 2) NOT NULL,
    description TEXT,
    PRIMARY KEY (id)
);

-- Insert customers
INSERT INTO customers (name, email, address) VALUES
    ('Alice Johnson', 'alice@example.com',   '123 Maple St, Springfield'),
    ('Bob Smith',     'bob@example.com',     '456 Oak Ave, Shelbyville'),
    ('Carol White',   'carol@example.com',   '789 Pine Rd, Capital City'),
    ('David Brown',   'david@example.com',   '321 Elm St, Ogdenville'),
    ('Eva Green',     'eva@example.com',     '654 Cedar Blvd, North Haverbrook');

-- Insert products
INSERT INTO products (name, price, description) VALUES
    ('Product A', 25.00,  'Entry-level widget'),
    ('Product B', 75.00,  'Mid-range gadget'),
    ('Product C', 40.00,  'Standard component'),
    ('Product D', 120.00, 'Premium device'),
    ('Product E', 200.00, 'Enterprise solution');

-- Insert orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
    (1, CURDATE() - INTERVAL  5 DAY, 100.00),
    (2, CURDATE() - INTERVAL 10 DAY, 200.00),
    (3, CURDATE() - INTERVAL 60 DAY,  75.00),
    (1, CURDATE() - INTERVAL  2 DAY, 160.00),
    (4, CURDATE() - INTERVAL 15 DAY, 300.00),
    (5, CURDATE() - INTERVAL 90 DAY,  50.00),
    (2, CURDATE() - INTERVAL  8 DAY, 130.00);

 SELECT DISTINCT c.id, c.name, c.email
FROM   customers c
JOIN   orders    o ON o.customer_id = c.id
WHERE  o.order_date >= CURDATE() - INTERVAL 30 DAY;

SELECT c.name,
       COALESCE(SUM(o.total_amount), 0.00) AS lifetime_total
FROM   customers c
LEFT JOIN orders o ON o.customer_id = c.id
GROUP  BY c.id, c.name
ORDER  BY lifetime_total DESC;

UPDATE products
SET    price = 45.00
WHERE  name  = 'Product C';

ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) NOT NULL DEFAULT 0.00
AFTER price;

SELECT   id, name, price
FROM     products
ORDER BY price DESC
LIMIT    3;

SELECT c.name AS customer_name,
       o.id   AS order_id,
       o.order_date,
       o.total_amount
FROM   orders    o
JOIN   customers c ON c.id = o.customer_id
ORDER  BY o.order_date DESC;


SELECT o.id AS order_id,
       c.name AS customer_name,
       o.order_date,
       o.total_amount
FROM   orders    o
JOIN   customers c ON c.id = o.customer_id
WHERE  o.total_amount > 150.00
ORDER  BY o.total_amount DESC;


CREATE TABLE order_items (
    id         INT            NOT NULL AUTO_INCREMENT,
    order_id   INT            NOT NULL,
    product_id INT            NOT NULL,
    quantity   INT            NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (order_id)   REFERENCES orders   (id),
    FOREIGN KEY (product_id) REFERENCES products (id)
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 2, 25.00),
    (1, 3, 1, 45.00),
    (2, 4, 1, 120.00),
    (2, 2, 1, 75.00),
    (3, 2, 1, 75.00),
    (4, 5, 1, 200.00),
    (5, 4, 2, 120.00),
    (5, 1, 1, 25.00),
    (6, 1, 2, 25.00),
    (7, 3, 1, 45.00),
    (7, 2, 1, 75.00);


    SELECT DISTINCT c.name
FROM   customers   c
JOIN   orders      o  ON o.customer_id  = c.id
JOIN   order_items oi ON oi.order_id    = o.id
JOIN   products    p  ON p.id           = oi.product_id
WHERE  p.name = 'Product A';


SELECT ROUND(AVG(total_amount), 2) AS average_order_total
FROM   orders;