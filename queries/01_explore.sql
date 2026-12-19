-- Look at the orders table
SELECT * FROM 'olist_orders_dataset.csv' LIMIT 10;

-- Day 1: look at each table (one row = ?)
SELECT * FROM orders LIMIT 10;
SELECT * FROM payments LIMIT 10;
SELECT * FROM items LIMIT 10;
SELECT * FROM products LIMIT 10;
SELECT * FROM customers LIMIT 10;
SELECT * FROM sellers LIMIT 10;
SELECT * FROM reviews LIMIT 10;

-- Total number of orders (result: 99,441)
SELECT COUNT(*) AS total_orders FROM orders;
