-- 04_reviews_vs_delivery.sql
-- Purpose: KPI 2 and KPI 3 - do late orders get lower review scores?

-- Late (1) vs on time or early (0): reviewed orders, average score, share of scores 1 or 2
SELECT e.is_late,
       COUNT(*) AS reviewed_orders,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100.0 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS low_review_pct
FROM eligible_orders e
JOIN reviews_latest r ON e.order_id = r.order_id
GROUP BY e.is_late;

-- Average score by size of delay
SELECT CASE WHEN e.days_diff <= 0 THEN '0 on time or early'
            WHEN e.days_diff <= 3 THEN '1 late 1-3 days'
            WHEN e.days_diff <= 7 THEN '2 late 4-7 days'
            WHEN e.days_diff <= 14 THEN '3 late 8-14 days'
            ELSE '4 late 15+ days' END AS delay_band,
       COUNT(*) AS reviewed_orders,
       ROUND(AVG(r.review_score), 2) AS avg_score
FROM eligible_orders e
JOIN reviews_latest r ON e.order_id = r.order_id
GROUP BY delay_band
ORDER BY delay_band;

-- Does the gap hold inside each state? (ignore states with fewer than 30 late reviewed orders)
SELECT e.customer_state, e.is_late,
       COUNT(*) AS reviewed_orders,
       ROUND(AVG(r.review_score), 2) AS avg_score
FROM eligible_orders e
JOIN reviews_latest r ON e.order_id = r.order_id
GROUP BY e.customer_state, e.is_late
ORDER BY e.customer_state, e.is_late;
