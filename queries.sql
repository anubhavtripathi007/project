-- Week2: queries.sql
-- Business reports and useful queries for Online Retail Project

-- 1. List all customers
SELECT * FROM Customers;

-- 2. List all products with low stock (<= 10)
SELECT product_id, name, stock FROM Products WHERE stock <= 10;

-- 3. Customer order history (joins)
SELECT c.customer_id, c.first_name, c.last_name, o.order_id, o.order_date, o.status, o.total_amount
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC;

-- 4. Order details with items
SELECT o.order_id, o.order_date, c.first_name, p.name, oi.quantity, oi.unit_price, (oi.quantity * oi.unit_price) AS line_total
FROM Orders o
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
JOIN Customers c ON o.customer_id = c.customer_id
ORDER BY o.order_id;

-- 5. Top selling products (by quantity)
SELECT p.product_id, p.name, SUM(oi.quantity) AS total_sold
FROM OrderItems oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.name
ORDER BY total_sold DESC
LIMIT 5;

-- 6. Total sales per day
SELECT order_date, SUM(total_amount) AS daily_sales
FROM Orders
GROUP BY order_date
ORDER BY order_date;

-- 7. Customers with total spend (descending)
SELECT c.customer_id, c.first_name, c.last_name, COALESCE(SUM(o.total_amount),0) AS total_spent
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC;

-- 8. Create a view for customer summaries
CREATE VIEW CustomerSummary AS
SELECT c.customer_id, c.first_name, c.last_name,
       COALESCE(SUM(o.total_amount),0) AS total_spent,
       COUNT(o.order_id) AS orders_count
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- 9. Using the view
SELECT * FROM CustomerSummary;

-- 10. Simple stored procedure (MySQL) to get orders by customer id
DELIMITER $$
CREATE PROCEDURE GetOrdersByCustomer(IN cust_id INT)
BEGIN
  SELECT o.order_id, o.order_date, o.status, o.total_amount
  FROM Orders o WHERE o.customer_id = cust_id;
END $$
DELIMITER ;

-- 11. Example function to calculate line total (MySQL)
DELIMITER $$
CREATE FUNCTION LineTotal(qty INT, price DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  RETURN qty * price;
END $$
DELIMITER ;

