-- 06_first_order_cohort_kpi5.sql
-- Purpose: KPI 5 - do customers whose FIRST order was late come back less often?
-- Rules:
--   * first order = the customer's earliest delivered order
--   * a repeat counts only if the next order is placed AFTER the first order was delivered
--     and within six months of that delivery
--   * only customers whose first delivery was at least six months before the dataset end are included
--   * dataset end = last purchase date among delivered orders (2018-08-29)

SELECT MAX(purchase_date) FROM customer_orders;     -- 2018-08-29

CREATE INDEX idx_co_customer ON customer_orders(customer_unique_id);

CREATE TABLE first_order_cohort AS
SELECT f.customer_unique_id,
       f.order_id AS first_order_id,
       f.is_late,
       e.delivered_date,
       CASE WHEN EXISTS (
              SELECT 1 FROM customer_orders s
              WHERE s.customer_unique_id = f.customer_unique_id
                AND s.order_number > 1
                AND s.purchase_date > e.delivered_date
                AND s.purchase_date <= date(e.delivered_date, '+6 months')
            ) THEN 1 ELSE 0 END AS repeat_6m
FROM customer_orders f
JOIN eligible_orders e ON f.order_id = e.order_id
WHERE f.order_number = 1
  AND e.delivered_date <= date((SELECT MAX(purchase_date) FROM customer_orders), '-6 months');

-- KPI 5 (expected: on time 49587 / 911 / 1.84%, late 2652 / 36 / 1.36%)
SELECT is_late,
       COUNT(*) AS customers,
       SUM(repeat_6m) AS returned,
       ROUND(100.0 * SUM(repeat_6m) / COUNT(*), 2) AS repeat_rate_pct
FROM first_order_cohort
GROUP BY is_late;

-- Season check: same comparison inside each delivery month
SELECT substr(delivered_date, 1, 7) AS month,
       is_late,
       COUNT(*) AS customers,
       SUM(repeat_6m) AS returned,
       ROUND(100.0 * SUM(repeat_6m) / COUNT(*), 2) AS repeat_rate_pct
FROM first_order_cohort
GROUP BY month, is_late
ORDER BY month, is_late;
