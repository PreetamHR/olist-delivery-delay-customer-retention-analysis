-- 02_eligible_orders.sql
-- Purpose: build one clean table of delivered orders with valid dates.
-- Business rule: an order is LATE when its delivery calendar date is after its estimated calendar date.
-- days_diff > 0 means late, 0 means on the estimated date, < 0 means early.

CREATE TABLE eligible_orders AS
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       date(o.order_purchase_timestamp) AS purchase_date,
       date(o.order_delivered_customer_date) AS delivered_date,
       date(o.order_estimated_delivery_date) AS estimated_date,
       CAST(julianday(date(o.order_delivered_customer_date))
          - julianday(date(o.order_estimated_delivery_date)) AS INTEGER) AS days_diff,
       CASE WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date)
            THEN 1 ELSE 0 END AS is_late
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL AND o.order_delivered_customer_date <> ''
  AND o.order_estimated_delivery_date IS NOT NULL AND o.order_estimated_delivery_date <> '';

-- Verify: 96470 orders, 6534 late
SELECT COUNT(*), SUM(is_late) FROM eligible_orders;

-- KPI 0: late delivery rate (expected 6.77). Use 100.0, not 100, to avoid integer division.
SELECT ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_rate_pct FROM eligible_orders;

-- KPI 1: average delay of late orders (expected 10.62 days)
SELECT ROUND(AVG(days_diff), 2) AS avg_delay_days FROM eligible_orders WHERE is_late = 1;
