-- 02_by_store.sql : every store in every period. Reliable = at least 20 orders in
-- that period. Stores below the line (including any with no orders) show no rate
-- and no rank.
WITH p(period, a, b) AS (VALUES ('Period 1','2026-08-01','2026-09-30'),
                                ('Period 2','2026-10-01','2026-11-30')),
t AS (
  SELECT s.store_code, s.store_name, s.store_type, s.date_opened, p.period,
         COUNT(o.order_id) AS orders,
         COALESCE(SUM(o.status='cancelled'),0) AS cancelled
  FROM stores s CROSS JOIN p
  LEFT JOIN orders o ON o.store_code=s.store_code AND o.order_date BETWEEN p.a AND p.b
  GROUP BY s.store_code, s.store_name, s.store_type, s.date_opened, p.period)
SELECT period, store_code, store_name, store_type, date_opened, orders, cancelled,
       CASE WHEN orders>=20 THEN ROUND(100.0*cancelled/orders,1) END AS rate_pct,
       CASE WHEN orders>=20 THEN 'reliable' ELSE 'below the line' END AS group_flag,
       CASE WHEN orders>=20 THEN RANK() OVER (PARTITION BY period, orders>=20 ORDER BY 100.0*cancelled/orders DESC) END AS rank_in_period
FROM t
ORDER BY period, (orders<20), rate_pct DESC, store_code;
