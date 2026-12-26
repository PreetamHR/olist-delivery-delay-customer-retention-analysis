-- 09_root_cause_handling_vs_transit.sql
-- Purpose: where is the time lost?
--   handling time = purchase to carrier pickup (seller side)
--   transit time  = carrier pickup to delivery (carrier side)

-- Late vs on time (one late order has no carrier date and is dropped)
SELECT e.is_late,
       COUNT(*) AS orders,
       ROUND(AVG(julianday(date(o.order_delivered_carrier_date)) - julianday(e.purchase_date)), 1) AS avg_days_to_carrier,
       ROUND(AVG(julianday(e.delivered_date) - julianday(date(o.order_delivered_carrier_date))), 1) AS avg_days_in_transit
FROM eligible_orders e
JOIN orders o ON e.order_id = o.order_id
WHERE o.order_delivered_carrier_date IS NOT NULL AND o.order_delivered_carrier_date <> ''
GROUP BY e.is_late;

-- Is the promised date realistic? Promised vs actual days, by state
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(julianday(estimated_date) - julianday(purchase_date)), 1) AS avg_promised_days,
       ROUND(AVG(julianday(delivered_date) - julianday(purchase_date)), 1) AS avg_actual_days,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_rate_pct
FROM eligible_orders
GROUP BY customer_state
HAVING COUNT(*) >= 30
ORDER BY late_rate_pct DESC;

-- Handling vs transit inside six states
SELECT e.customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(julianday(date(o.order_delivered_carrier_date)) - julianday(e.purchase_date)), 1) AS avg_days_to_carrier,
       ROUND(AVG(julianday(e.delivered_date) - julianday(date(o.order_delivered_carrier_date))), 1) AS avg_days_in_transit
FROM eligible_orders e
JOIN orders o ON e.order_id = o.order_id
WHERE o.order_delivered_carrier_date IS NOT NULL AND o.order_delivered_carrier_date <> ''
  AND e.customer_state IN ('SP','RJ','BA','AL','MA','CE')
GROUP BY e.customer_state;
