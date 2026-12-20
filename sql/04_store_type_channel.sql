-- 04_store_type_channel.sql : store type x channel x period. Unregistered stays in as a
-- labelled non-channel row. A cell with fewer than 20 orders shows its counts but no rate.
SELECT CASE WHEN o.order_date<='2026-09-30' THEN 'Period 1' ELSE 'Period 2' END AS period,
       s.store_type,
       COALESCE(c.sign_up_channel,'unregistered (not a channel)') AS channel,
       COUNT(*) AS orders, SUM(o.status='cancelled') AS cancelled,
       CASE WHEN COUNT(*)>=20 THEN ROUND(100.0*SUM(o.status='cancelled')/COUNT(*),1) END AS rate_pct,
       CASE WHEN COUNT(*)>=20 THEN 'reliable' ELSE 'below the line' END AS group_flag
FROM orders o
JOIN stores s ON s.store_code=o.store_code
LEFT JOIN customers c ON c.customer_id=o.customer_id
WHERE o.order_date BETWEEN '2026-08-01' AND '2026-11-30'
GROUP BY period, s.store_type, channel
ORDER BY period, s.store_type, channel;
