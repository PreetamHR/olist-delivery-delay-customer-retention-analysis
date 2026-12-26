-- 08_problem_areas.sql
-- Purpose: where are the delivery problems? By state, by seller and by month.
-- Rule: only groups with at least 30 orders are ranked.

-- Late rate by state, plus each state's share of all late orders
SELECT customer_state,
       COUNT(*) AS delivered_orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_rate_pct,
       ROUND(100.0 * SUM(is_late) / (SELECT SUM(is_late) FROM eligible_orders), 2) AS share_of_all_late
FROM eligible_orders
GROUP BY customer_state
HAVING COUNT(*) >= 30
ORDER BY late_rate_pct DESC;

-- Orders more than 7 days late, by state
SELECT customer_state,
       COUNT(*) AS orders,
       SUM(CASE WHEN days_diff > 7 THEN 1 ELSE 0 END) AS late_over_7_days,
       ROUND(100.0 * SUM(CASE WHEN days_diff > 7 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_over_7_pct
FROM eligible_orders
GROUP BY customer_state
HAVING COUNT(*) >= 30
ORDER BY late_over_7_pct DESC;

-- One row per order and seller (an order can contain items from several sellers)
CREATE TABLE seller_orders AS
SELECT DISTINCT i.order_id, i.seller_id
FROM order_items i
JOIN eligible_orders e ON i.order_id = e.order_id;

-- Top 15 sellers by number of late orders (minimum 30 orders)
SELECT so.seller_id,
       COUNT(*) AS orders,
       SUM(e.is_late) AS late_orders,
       ROUND(100.0 * SUM(e.is_late) / COUNT(*), 2) AS late_rate_pct
FROM seller_orders so
JOIN eligible_orders e ON so.order_id = e.order_id
GROUP BY so.seller_id
HAVING COUNT(*) >= 30
ORDER BY late_orders DESC
LIMIT 15;

-- Late rate by purchase month (Nov 2017, Feb 2018 and Mar 2018 stand out)
SELECT substr(purchase_date, 1, 7) AS month,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_rate_pct
FROM eligible_orders
GROUP BY month
ORDER BY month;
