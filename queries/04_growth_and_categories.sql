-- =====================================================================
-- Day 4: Month-over-month growth and top product categories
-- Revenue definition: SUM(items.price), excludes freight, delivered orders only
-- Period for growth: Jan 2017 onward (2016 has almost no data)
-- =====================================================================


-- Question: How fast did monthly revenue grow or fall from one month to the next?
-- Method: Build a monthly revenue table (CTE), then use LAG() to bring in the
--         previous month's revenue and calculate the percentage change.
-- Result: Biggest rise: Feb 2017 (+109.5%), but from a very small base of 112K.
--         Biggest rise on a larger base: Nov 2017 (+52.4%, to 988K).
--         Biggest fall: Dec 2017 (-26.5%, to 726K), right after the Nov spike.
--         Jan 2018 recovered (+27.4%, to 925K). From Feb 2018 monthly changes
--         stayed between -12.4% and +15.4% with no sustained growth.
-- So what: Growth came in 2017. By 2018 revenue had plateaued, and Aug 2018 (839K) was about 14% below the May 2018 high (978K). Growth now depends on new drivers, not just more of the same.
-- Note: The first month (Jan 2017) shows NULL growth because it has no previous month.
-- Note: Nov 2017 looks like a one-off spike (likely a sale event, but the data does not say so).
WITH monthly AS (
  SELECT strftime(o.order_purchase_timestamp, '%Y-%m') AS month,
  ROUND(SUM(i.price), 2) AS item_revenue
  FROM orders o
  JOIN items i ON o.order_id = i.order_id
  WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  GROUP BY month
)
SELECT month, 
  item_revenue,
  LAG(item_revenue) OVER (ORDER BY month) AS prev_month,
  ROUND(100.0 * (item_revenue - LAG(item_revenue) OVER (ORDER BY month)) / LAG(item_revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;


-- Question: Which product categories bring in the most revenue?
-- Method: JOIN orders, items and products, then LEFT JOIN the translation table
--         to get English category names. COALESCE falls back to the Portuguese
--         name, then to 'unknown' for products with no category.
-- Result: Top 3 by item revenue:
--         1) health_beauty   1,233,132 (8,647 orders, about 143 per order)
--         2) watches_gifts   1,166,177 (5,495 orders, about 212 per order)
--         3) bed_bath_table  1,023,435 (9,272 orders, about 110 per order)
--         Next: sports_leisure 954,853; furniture_decor 711,928;
--         housewares 615,629; cool_stuff 610,204; auto 578,967; toys 471,286.
-- So what: bed_bath_table has the most orders but the lowest value per order of the top 3. watches_gifts earns almost as much from far fewer orders, so each of its orders is worth about twice as much.
-- Note: An order can contain items from several categories, so the order counts per category add up to more than the total number of orders.
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
  COUNT(DISTINCT o.order_id) AS orders,
  ROUND(SUM(i.price), 2)     AS item_revenue
FROM orders o
JOIN items i ON o.order_id = i.order_id
JOIN products p ON i.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY item_revenue DESC
LIMIT 10;


-- Question: How concentrated is revenue in the top 10 categories?
-- Method: Total revenue per category (CTE), rank categories with RANK(),
--         then divide the revenue of ranks 1 to 10 by total revenue.
-- Result: The top 10 categories make 62.4% of item revenue, out of 74 categories.
-- So what: Revenue is concentrated but not dependent on one category. The top 10 carry about 62% and the other 64 carry about 38%, so a category-level strategy should focus on the top 10 without ignoring the tail.
WITH cat AS (
  SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
  SUM(i.price) AS rev
  FROM orders o
  JOIN items i ON o.order_id = i.order_id
  JOIN products p ON i.product_id = p.product_id
  LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
  WHERE o.order_status = 'delivered'
  GROUP BY category
),
ranked AS (
  SELECT category, rev,
  RANK() OVER (ORDER BY rev DESC) AS rnk
  FROM cat
)
SELECT ROUND(100.0 * SUM(CASE WHEN rnk <= 10 THEN rev END) / SUM(rev), 1) AS top10_share_pct,
  COUNT(*) AS total_categories
  FROM ranked;
