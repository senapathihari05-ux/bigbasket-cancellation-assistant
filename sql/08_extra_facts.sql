-- 08_extra_facts.sql : the extra facts in FACTS.md. Each block is labelled with its fact.
-- Dark-store website order = an order at a Dark Store from a customer who signed up on the website.

-- F_change: change in points, the difference of the rounded rates
SELECT ROUND(ROUND(p2.r,1) - ROUND(p1.r,1),1) AS change_points FROM
 (SELECT 100.0*SUM(status='cancelled')/COUNT(*) AS r FROM orders WHERE order_date BETWEEN '2026-08-01' AND '2026-09-30') p1,
 (SELECT 100.0*SUM(status='cancelled')/COUNT(*) AS r FROM orders WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30') p2;

-- F_dsw_per_store: website orders per dark store, mean of the reliable dark stores' own counts, each period
WITH c AS (
  SELECT CASE WHEN o.order_date<='2026-09-30' THEN 'Period 1' ELSE 'Period 2' END AS period,
         s.store_code, COUNT(*) AS n_all,
         SUM(cu.sign_up_channel='website') AS web
  FROM orders o JOIN stores s ON s.store_code=o.store_code
  LEFT JOIN customers cu ON cu.customer_id=o.customer_id
  WHERE s.store_type='Dark Store' AND o.order_date BETWEEN '2026-08-01' AND '2026-11-30'
  GROUP BY period, s.store_code HAVING COUNT(*)>=20)
SELECT period, COUNT(*) AS reliable_dark_stores, ROUND(AVG(web),2) AS mean_website_orders_per_store FROM c GROUP BY period;

-- F_vjw_central: Vijayawada Central website orders against its other orders, Period 2
SELECT CASE WHEN cu.sign_up_channel='website' THEN 'website' ELSE 'other' END AS grp,
       COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) AS rate_pct
FROM orders o JOIN stores s ON s.store_code=o.store_code
LEFT JOIN customers cu ON cu.customer_id=o.customer_id
WHERE s.store_name='Vijayawada Central' AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY grp;

-- F_p2_outside: Period 2 orders outside dark-store website
SELECT COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) AS rate_pct
FROM orders o JOIN stores s ON s.store_code=o.store_code
LEFT JOIN customers cu ON cu.customer_id=o.customer_id
WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
  AND NOT (s.store_type='Dark Store' AND COALESCE(cu.sign_up_channel,'none')='website');

-- F_p1_dsw: the same group in Period 1, for comparison
SELECT COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) AS rate_pct
FROM orders o JOIN stores s ON s.store_code=o.store_code
JOIN customers cu ON cu.customer_id=o.customer_id
WHERE o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
  AND s.store_type='Dark Store' AND cu.sign_up_channel='website';

-- F_p2_dsw_lost: Period 2 value lost in dark-store website orders
SELECT COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       SUM(CASE WHEN o.status='cancelled' THEN o.order_value END) AS value_lost_inr
FROM orders o JOIN stores s ON s.store_code=o.store_code
JOIN customers cu ON cu.customer_id=o.customer_id
WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
  AND s.store_type='Dark Store' AND cu.sign_up_channel='website';

-- F_dark_split: Period 2, each dark store, website sign-up orders against its other orders
SELECT s.store_name,
       CASE WHEN cu.sign_up_channel='website' THEN 'website' ELSE 'other' END AS grp,
       COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       CASE WHEN COUNT(*)>=20 THEN ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) END AS rate_pct
FROM orders o JOIN stores s ON s.store_code=o.store_code
LEFT JOIN customers cu ON cu.customer_id=o.customer_id
WHERE s.store_type='Dark Store' AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY s.store_name, grp ORDER BY s.store_name, grp DESC;

-- F_opening: opening dates of stores below the line (fewer than 20 orders in Period 2)
SELECT s.store_name, s.date_opened, COUNT(o.order_id) AS p2_orders
FROM stores s LEFT JOIN orders o ON o.store_code=s.store_code
     AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY s.store_code, s.store_name, s.date_opened HAVING COUNT(o.order_id)<20;

-- F_ratings: mean rating per period over rated delivered orders, to 2 decimals
SELECT CASE WHEN order_date<='2026-09-30' THEN 'Period 1' ELSE 'Period 2' END AS period,
       COUNT(rating) AS rated_orders, ROUND(AVG(rating),2) AS mean_rating
FROM orders WHERE status='delivered' AND rating IS NOT NULL
  AND order_date BETWEEN '2026-08-01' AND '2026-11-30' GROUP BY period;

-- F_cancelled_with_delivery_date: cancelled orders that still carry a delivery date
SELECT COUNT(*) AS n FROM orders WHERE status='cancelled' AND delivery_date IS NOT NULL;

-- F_scope: what the data covers
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order,
       COUNT(*) AS orders, COUNT(DISTINCT store_code) AS stores_with_orders FROM orders;
