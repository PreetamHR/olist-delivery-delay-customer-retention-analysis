-- 05_customer_orders_repeat_rate.sql
-- Purpose: number each customer's delivered orders in time order and measure overall repeat buying (KPI 4).
-- Customers are identified by customer_unique_id (customer_id changes with every order).

CREATE TABLE customer_orders AS
SELECT e.order_id,
       e.customer_unique_id,
       e.is_late,
       e.days_diff,
       o.order_purchase_timestamp AS purchase_ts,
       date(o.order_purchase_timestamp) AS purchase_date,
       ROW_NUMBER() OVER (
         PARTITION BY e.customer_unique_id
         ORDER BY o.order_purchase_timestamp, e.order_id
       ) AS order_number
FROM eligible_orders e
JOIN orders o ON e.order_id = o.order_id;

SELECT COUNT(*) FROM customer_orders;               -- expected 96470

-- KPI 4: repeat purchase rate (expected 93350 customers, 2801 repeat, 3.00%)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN n >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct
FROM (
  SELECT customer_unique_id, COUNT(*) AS n
  FROM customer_orders
  GROUP BY customer_unique_id
);

-- How many repeat customers placed their second order on the same day as the first? (expected 829 of 2801)
SELECT COUNT(*) AS repeat_customers,
       SUM(CASE WHEN a.purchase_date = b.purchase_date THEN 1 ELSE 0 END) AS second_order_same_day
FROM customer_orders a
JOIN customer_orders b
  ON a.customer_unique_id = b.customer_unique_id
 AND a.order_number = 1
 AND b.order_number = 2;

-- Delivered orders per purchase month (shows that delivered orders effectively end in Aug 2018)
SELECT substr(purchase_date, 1, 7) AS month, COUNT(*) AS orders
FROM customer_orders
GROUP BY month
ORDER BY month;
