-- =====================================================================
-- Day 3: Customers, reviews and monthly revenue
-- Revenue definition used in this project:
--   revenue = SUM(items.price), excludes freight, delivered orders only
-- =====================================================================


-- Question: How many real people ordered more than once?
-- Method: Group customers by customer_unique_id (one per person) and keep those with more than one customer_id (one per order).
-- Result: 2,997 repeat buyers out of 96,096 real people (3.1%).
-- So what: Very few customers come back. Repeat purchase is a large untapped opportunity, or a feature of this marketplace, to be examined in the retention analysis.
SELECT COUNT(*) AS repeat_buyers
  FROM (
  SELECT customer_unique_id
  FROM customers
  GROUP BY customer_unique_id
  HAVING COUNT(*) > 1
  );


-- Question: How many orders have no review at all?
-- Method: LEFT JOIN orders to reviews and keep orders with no match.
-- Result: 768 orders have no review.
-- So what: Review analysis will cover about 99.2% of orders, not all of them. This also confirms every review row points to an existing order.
SELECT COUNT(*) AS orders_without_review
  FROM orders o
  LEFT JOIN reviews r ON o.order_id = r.order_id
  WHERE r.order_id IS NULL;


-- Question: Which orders have more than one review row?
-- Method: GROUP BY order_id on reviews and keep those with more than one row.
-- Result: Several orders have 2 or 3 review rows (top 3 have 3 each).
-- So what: Reviews are not one per order. Reduce to one row per order before joining to orders, or order counts and revenue get inflated.
-- Note: Earlier check showed 551 extra review rows beyond one per order.
SELECT order_id, COUNT(*) AS review_rows
  FROM reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
  ORDER BY review_rows DESC
  LIMIT 10;


-- Question: How did monthly orders and revenue change over time?
-- Method: JOIN orders to items, delivered orders only, GROUP BY purchase month.
--         COUNT(DISTINCT order_id) because an order with 3 items becomes 3 rows
--         after the join, and a plain COUNT(*) would count it three times.
-- Result: Sep 2016 to Aug 2018 (23 months with data). Revenue grew from
--         about 112K (Jan 2017) to about 988K (Nov 2017, the peak) and then stayed
--         roughly between 830K and 980K per month through 2018.
-- So what: Strong growth through 2017, then a plateau in 2018, so the growth question shifts from acquiring volume to what drives the next step up.
-- Note: Nov 2017 is a sharp spike (7,289 orders vs 4,478 in Oct), which is likely a seasonal sale event, but the data does not say so.
-- Note: Sep 2016 and Dec 2016 have 1 order each, and Nov 2016 is missing, so 2016 is not usable for trends. The data stops at Aug 2018, so the last month may be incomplete and should not be read as a decline.
SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS month,
  COUNT(DISTINCT o.order_id) AS orders,
  ROUND(SUM(i.price), 2) AS item_revenue
  FROM orders o
  JOIN items i ON o.order_id = i.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY month
  ORDER BY month;
