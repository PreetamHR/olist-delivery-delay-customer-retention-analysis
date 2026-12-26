-- 01_data_quality_checks.sql
-- Purpose: check the raw tables before any analysis. Nothing is modified here.
-- Run in DB Browser for SQLite (Execute SQL tab). Each query is independent.

-- Row counts (expected: orders 99441, customers 99441, order_items 112650,
-- order_reviews 99224, order_payments 103886, products 32951, sellers 3095)
SELECT COUNT(*) FROM orders;

-- Order status distribution
SELECT order_status, COUNT(*) FROM orders GROUP BY order_status;

-- Unique customers (customer_id is NOT a person; customer_unique_id is). Expected: 96096
SELECT COUNT(DISTINCT customer_unique_id) FROM customers;

-- Check 1: is each order listed once?
SELECT COUNT(*), COUNT(DISTINCT order_id) FROM orders;

-- Check 2: do delivered orders have their dates?
SELECT COUNT(*) AS delivered_orders,
  SUM(CASE WHEN order_delivered_customer_date IS NULL OR order_delivered_customer_date = '' THEN 1 ELSE 0 END) AS missing_delivery_date,
  SUM(CASE WHEN order_estimated_delivery_date IS NULL OR order_estimated_delivery_date = '' THEN 1 ELSE 0 END) AS missing_estimated_date
FROM orders
WHERE order_status = 'delivered';

-- Check 3: date format (YYYY-MM-DD HH:MM:SS; estimated date has no time of day)
SELECT order_purchase_timestamp, order_delivered_customer_date, order_estimated_delivery_date
FROM orders WHERE order_status = 'delivered' LIMIT 5;

SELECT COUNT(*) FROM orders WHERE order_estimated_delivery_date NOT LIKE '% 00:00:00';

-- Check 4: date range and impossible dates
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;

SELECT COUNT(*) FROM orders
WHERE order_status = 'delivered'
  AND date(order_delivered_customer_date) < date(order_purchase_timestamp);

-- Check 5: effect of the calendar-date rule for "late"
SELECT
  SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_exact_time,
  SUM(CASE WHEN date(order_delivered_customer_date) > date(order_estimated_delivery_date) THEN 1 ELSE 0 END) AS late_by_date,
  COUNT(*) AS delivered_with_dates
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL AND order_delivered_customer_date <> ''
  AND order_estimated_delivery_date IS NOT NULL AND order_estimated_delivery_date <> '';

-- Check 6: reviews
SELECT review_score, COUNT(*) FROM order_reviews GROUP BY review_score;

SELECT COUNT(*) FROM (
  SELECT order_id FROM order_reviews GROUP BY order_id HAVING COUNT(*) > 1
);                                                  -- orders with more than one review (547)

SELECT COUNT(*) FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE r.order_id IS NULL;                           -- orders with no review (768)

-- Check 7: table links
SELECT COUNT(*) FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;                        -- expected 0

SELECT o.order_status, COUNT(*)
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL
GROUP BY o.order_status;                            -- orders without items: none are delivered
