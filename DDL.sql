-- Week1: DDL.sql
-- Online Retail Sales Database Design (MySQL - beginner friendly)

-- Drop tables if exist (safe re-run)
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;

-- Customers table
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Orders table
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE DEFAULT (CURRENT_DATE),
    status VARCHAR(30) DEFAULT 'Pending',
    total_amount DECIMAL(12,2) DEFAULT 0.00,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- OrderItems table (many-to-one Orders -> OrderItems)
CREATE TABLE OrderItems (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Payments table
CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATE DEFAULT (CURRENT_DATE),
    amount DECIMAL(12,2) NOT NULL,
    method VARCHAR(50),
    status VARCHAR(30) DEFAULT 'Completed',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- Sample data (small, fresher-style)
INSERT INTO Customers (first_name, last_name, email, phone, city) VALUES
('Alice','Sharma','alice@example.com','9000000001','Delhi'),
('Bob','Verma','bob@example.com','9000000002','Mumbai'),
('Charlie','Khan','charlie@example.com','9000000003','Bengaluru');

INSERT INTO Products (name, category, price, stock) VALUES
('Wireless Mouse','Electronics',799.00,50),
('Laptop Stand','Accessories',1299.00,30),
('USB-C Charger','Electronics',499.00,100),
('Notebook','Stationery',99.00,200);

-- Create a simple order for testing
INSERT INTO Orders (customer_id, order_date, status, total_amount) VALUES
(1, '2025-10-01', 'Completed', 2098.00),
(2, '2025-10-02', 'Pending', 499.00);

INSERT INTO OrderItems (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 799.00),
(1, 2, 1, 1299.00),
(2, 3, 1, 499.00);

INSERT INTO Payments (order_id, payment_date, amount, method, status) VALUES
(1, '2025-10-01', 2098.00, 'Credit Card', 'Completed');

-- Simple trigger example (optional, beginner-friendly)
DELIMITER $$
CREATE TRIGGER trg_update_order_total
AFTER INSERT ON OrderItems
FOR EACH ROW
BEGIN
  UPDATE Orders
  SET total_amount = (SELECT COALESCE(SUM(quantity * unit_price),0) FROM OrderItems WHERE order_id = NEW.order_id)
  WHERE order_id = NEW.order_id;
END$$
DELIMITER ;

-- Note: Some MySQL clients require different DELIMITER handling.
