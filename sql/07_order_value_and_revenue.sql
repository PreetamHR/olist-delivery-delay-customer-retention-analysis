-- 07_order_value_and_revenue.sql
-- Purpose: KPI 6 - order value (item price + freight). This is order value, not profit.
-- One row per order: multi-item orders are summed once.

CREATE TABLE order_values AS
SELECT order_id, ROUND(SUM(price + freight_value), 2) AS order_value
FROM order_items
GROUP BY order_id;

SELECT COUNT(*) FROM order_values;                  -- expected 98666

-- Order value carried by late vs on-time orders ("exposed" to a poor delivery experience, not revenue lost)
SELECT e.is_late,
       COUNT(*) AS orders,
       ROUND(SUM(v.order_value), 2) AS revenue
FROM eligible_orders e
JOIN order_values v ON e.order_id = v.order_id
GROUP BY e.is_late;

-- Revenue per customer by first-order group, plus follow-up revenue in the six months after delivery
SELECT f.is_late,
       COUNT(DISTINCT f.customer_unique_id) AS customers,
       ROUND(SUM(v.order_value), 2) AS total_revenue,
       ROUND(SUM(v.order_value) / COUNT(DISTINCT f.customer_unique_id), 2) AS revenue_per_customer,
       ROUND(SUM(CASE WHEN c.order_number > 1
                       AND c.purchase_date > f.delivered_date
                       AND c.purchase_date <= date(f.delivered_date, '+6 months')
                      THEN v.order_value ELSE 0 END)
             / COUNT(DISTINCT f.customer_unique_id), 2) AS followup_revenue_per_customer
FROM first_order_cohort f
JOIN customer_orders c ON c.customer_unique_id = f.customer_unique_id
JOIN order_values v ON v.order_id = c.order_id
GROUP BY f.is_late;

-- Do late orders differ in size? Average price and freight per order
SELECT e.is_late,
       ROUND(AVG(i.price_sum), 2) AS avg_price,
       ROUND(AVG(i.freight_sum), 2) AS avg_freight
FROM eligible_orders e
JOIN (SELECT order_id, SUM(price) AS price_sum, SUM(freight_value) AS freight_sum
      FROM order_items GROUP BY order_id) i ON e.order_id = i.order_id
GROUP BY e.is_late;
