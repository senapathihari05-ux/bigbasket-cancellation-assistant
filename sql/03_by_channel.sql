-- 03_by_channel.sql : sign-up channel by period. Unregistered orders (NULL
-- customer_id) stay in the totals as a labelled non-channel row and are never ranked.
WITH x AS (
  SELECT CASE WHEN o.order_date<='2026-09-30' THEN 'Period 1' ELSE 'Period 2' END AS period,
         c.sign_up_channel AS channel, o.status
  FROM orders o LEFT JOIN customers c ON c.customer_id=o.customer_id
  WHERE o.order_date BETWEEN '2026-08-01' AND '2026-11-30'),
g AS (
  SELECT period, COALESCE(channel,'unregistered (not a channel)') AS channel,
         channel IS NOT NULL AS is_channel,
         COUNT(*) AS orders, SUM(status='cancelled') AS cancelled,
         ROUND(100.0*SUM(status='cancelled')/COUNT(*),1) AS rate_pct
  FROM x GROUP BY period, channel)
SELECT period, channel, orders, cancelled, rate_pct,
       CASE WHEN is_channel THEN RANK() OVER (PARTITION BY period, is_channel ORDER BY rate_pct DESC) END AS rank_among_channels
FROM g ORDER BY period, is_channel DESC, rate_pct DESC;
