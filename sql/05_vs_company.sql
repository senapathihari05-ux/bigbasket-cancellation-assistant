-- 05_vs_company.sql : reliable Period 2 stores above the cluster rate.
-- Cluster rate = Period 2 cancelled / all Period 2 orders. Both rates are the
-- rounded 1-decimal figures so the comparison matches what the fact sheet shows.
WITH cluster AS (
  SELECT ROUND(100.0*SUM(status='cancelled')/COUNT(*),1) AS cluster_rate
  FROM orders WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30'),
sp AS (
  SELECT s.store_name, COUNT(*) AS orders,
         ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) AS rate_pct
  FROM orders o JOIN stores s ON s.store_code=o.store_code
  WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
  GROUP BY s.store_code, s.store_name HAVING COUNT(*)>=20)
SELECT sp.store_name, sp.orders, sp.rate_pct, c.cluster_rate
FROM sp CROSS JOIN cluster c WHERE sp.rate_pct > c.cluster_rate
ORDER BY sp.rate_pct DESC, sp.store_name;
