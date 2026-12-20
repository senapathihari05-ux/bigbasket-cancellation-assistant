-- 02_counts.sql : the numbers CLEANING.md quotes. Run after 01_clean.sql.
-- needs the stores table, so run it where ops.db is attached as ops (see README)
SELECT 'raw rows' AS item, COUNT(*) AS n FROM raw
UNION ALL SELECT 'duplicates removed', (SELECT COUNT(*) FROM raw) - (SELECT COUNT(*) FROM s1)
UNION ALL SELECT 'quarantined', COUNT(*) FROM quarantine
UNION ALL SELECT 'clean', COUNT(*) FROM clean_orders
UNION ALL SELECT 'order_id blank (COUNTA gap)', COUNT(*) FROM s2 WHERE order_id IS NULL
UNION ALL SELECT 'negative values (clean)', COUNT(*) FROM clean_orders WHERE order_value < 0
UNION ALL SELECT 'blank values (clean)', COUNT(*) FROM clean_orders WHERE order_value IS NULL
UNION ALL SELECT 'duplicate ids (clean)', COUNT(*) - COUNT(DISTINCT order_id) FROM clean_orders
UNION ALL SELECT 'ratings set to blank', COUNT(*) FROM s2 WHERE rating IS NULL AND rating_text <> ''
UNION ALL SELECT 'unknown status', COUNT(*) FROM s2 WHERE status LIKE 'UNKNOWN%'
UNION ALL SELECT 'unparsed order_date', COUNT(*) FROM s2 WHERE order_date IS NULL
UNION ALL SELECT 'city differs from store city', COUNT(*) FROM s2 JOIN stores st USING (store_code) WHERE s2.city_trimmed <> st.city;
-- control totals
SELECT COUNT(*) orders, SUM(status='delivered') delivered, SUM(status='cancelled') cancelled,
       ROUND(100.0*SUM(status='cancelled')/COUNT(*),1) rate_pct,
       SUM(CASE WHEN status='delivered' THEN order_value END) delivered_revenue_inr,
       ROUND(AVG(order_value),2) mean_order_value FROM clean_orders;
-- median order value
SELECT AVG(order_value) AS median_order_value FROM (
  SELECT order_value FROM clean_orders ORDER BY order_value
  LIMIT 2 - (SELECT COUNT(*) FROM clean_orders) % 2
  OFFSET (SELECT (COUNT(*) - 1) / 2 FROM clean_orders));
-- city by status pivot
SELECT city, SUM(status='delivered') delivered, SUM(status='cancelled') cancelled, COUNT(*) total
FROM clean_orders GROUP BY city ORDER BY city;
-- reconciliation against the cleaned table the company already holds
SELECT (SELECT COUNT(*) FROM clean_orders) AS mine, (SELECT COUNT(*) FROM orders) AS ops_db,
       (SELECT COUNT(*) FROM clean_orders) - (SELECT COUNT(*) FROM orders) AS difference;
SELECT COUNT(*) AS rows_in_mine_not_in_ops FROM clean_orders c
 WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_id=c.order_id AND o.order_value=c.order_value
   AND o.status=c.status AND o.order_date=c.order_date AND COALESCE(o.rating,0)=COALESCE(c.rating,0));
