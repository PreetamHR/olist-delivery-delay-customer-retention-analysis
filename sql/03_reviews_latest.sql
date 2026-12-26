-- 03_reviews_latest.sql
-- Purpose: keep ONE review per order (the most recent), so orders with several reviews are not counted twice.

CREATE TABLE reviews_latest AS
SELECT order_id, review_score
FROM (
  SELECT order_id, review_score,
         ROW_NUMBER() OVER (
           PARTITION BY order_id
           ORDER BY review_answer_timestamp DESC, review_id DESC
         ) AS rn
  FROM order_reviews
)
WHERE rn = 1;

-- Verify: both numbers should be 98673
SELECT COUNT(*), COUNT(DISTINCT order_id) FROM reviews_latest;
