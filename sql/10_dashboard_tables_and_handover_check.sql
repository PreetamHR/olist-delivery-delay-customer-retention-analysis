-- 10_dashboard_tables_and_handover_check.sql
-- Purpose: build the flat tables that feed the Power BI dashboard, then check handover time as an early-warning signal.
-- Export dashboard_orders, first_order_cohort and seller_summary as CSV (File > Export > Table(s) as CSV file).

CREATE TABLE dashboard_orders AS
SELECT e.order_id,
       e.customer_unique_id,
       e.customer_state,
       e.purchase_date,
       e.delivered_date,
       e.estimated_date,
       e.days_diff,
       e.is_late,
       CASE WHEN e.days_diff > 7 THEN 1 ELSE 0 END AS severe_late,
       r.review_score,
       v.order_value,
       julianday(date(o.order_delivered_carrier_date)) - julianday(e.purchase_date) AS days_to_carrier,
       julianday(e.delivered_date) - julianday(date(o.order_delivered_carrier_date)) AS days_in_transit,
       co.order_number
FROM eligible_orders e
JOIN orders o ON e.order_id = o.order_id
JOIN customer_orders co ON e.order_id = co.order_id
LEFT JOIN reviews_latest r ON e.order_id = r.order_id
LEFT JOIN order_values v ON e.order_id = v.order_id;

-- Verify: 96470, 95824, 96470, 96469
SELECT COUNT(*), COUNT(review_score), COUNT(order_value), COUNT(days_in_transit) FROM dashboard_orders;

CREATE TABLE seller_summary AS
SELECT so.seller_id,
       COUNT(*) AS orders,
       SUM(e.is_late) AS late_orders,
       ROUND(100.0 * SUM(e.is_late) / COUNT(*), 2) AS late_rate_pct
FROM seller_orders so
JOIN eligible_orders e ON so.order_id = e.order_id
GROUP BY so.seller_id;

-- Does a slow handover predict a late order?
-- (expected late rates: 4.57%, 6.40%, 8.55%, 21.68%)
SELECT CASE WHEN days_to_carrier <= 2 THEN '1: 0-2 days'
            WHEN days_to_carrier <= 4 THEN '2: 3-4 days'
            WHEN days_to_carrier <= 7 THEN '3: 5-7 days'
            ELSE '4: 8+ days' END AS handling_band,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_rate_pct
FROM dashboard_orders
WHERE days_to_carrier IS NOT NULL
GROUP BY handling_band
ORDER BY handling_band;
