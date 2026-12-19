import db

-- Question: What share of orders end up delivered, and what happens to the rest?
-- Method: GROUP BY order_status on the orders table.
-- Result: 96,478 of 99,441 orders (97.0%) delivered. 625 cancelled, 609 unavailable, 1,107 still marked shipped, 314 invoiced, 301 processing, 7 created/approved.
-- So what: Almost all orders complete. Cancelled and unavailable orders (about 1.2%) bring in no revenue, so revenue queries filter to delivered only.

SELECT order_status, COUNT(*) AS orders
  FROM orders
  GROUP BY order_status
  ORDER BY orders DESC;

SELECT order_status, 
  COUNT(*) AS orders,
  ROUND(COUNT(*) / SUM(COUNT(*)) * 100 OVER(), 2) AS pct,
  FROM orders
  GROUP BY order_status
  ORDER BY orders DESC;

-- Question: Is there exactly one review row per order?
-- Method: Compare total rows, unique review_id and unique order_id in reviews.
-- Result: 99,224 rows, 98,410 unique review_id, 98,673 unique orders.
-- So what: Not one-to-one. 551 orders have extra review rows and 768 orders have none. Reviews must be reduced to one row per order before joining, or counts inflate.

SELECT COUNT(*) AS total_rows,
COUNT(DISTINCT review_id) AS unique_reviews
COUNT(DISTINCT order_ids) AS unique_orders
FROM reviews;

-- Question: How many orders come from returning customers?
-- Method: Compare unique customer_id (one per order) with unique customer_unique_id (one per person).
-- Result: 99,441 customer_ids vs 96,096 real people, a gap of 3,345 extra orders.
-- So what: Very few returning customers (about 3% of orders). Retention is a weakness or a feature of this marketplace, to be examined in the retention analysis.

SELECT COUNT(DISTINCT customer_id) AS customer_ids,
  COUNT(DISTINCT customer_unique_id) AS real_people
  FROM customers;
