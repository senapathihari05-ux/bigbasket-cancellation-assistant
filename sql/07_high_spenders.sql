-- 07_high_spenders.sql : customers above the average delivered spend.
-- Spend = delivered order_value per registered customer over all clean orders.
-- The average is taken over customers who have at least one delivered order.
SELECT s.customer_id, s.spend
FROM (SELECT customer_id, SUM(order_value) AS spend
      FROM orders WHERE status='delivered' AND customer_id IS NOT NULL
      GROUP BY customer_id) AS s
WHERE s.spend > (SELECT AVG(spend) FROM (SELECT SUM(order_value) AS spend FROM orders
                 WHERE status='delivered' AND customer_id IS NOT NULL GROUP BY customer_id))
ORDER BY s.spend DESC;
-- results.json values:
SELECT ROUND(AVG(spend),2) AS average_inr,
       (SELECT COUNT(*) FROM (SELECT SUM(order_value) AS spend FROM orders
          WHERE status='delivered' AND customer_id IS NOT NULL GROUP BY customer_id)
        WHERE spend > (SELECT AVG(spend) FROM (SELECT SUM(order_value) AS spend FROM orders
          WHERE status='delivered' AND customer_id IS NOT NULL GROUP BY customer_id))) AS customers_above
FROM (SELECT SUM(order_value) AS spend FROM orders
      WHERE status='delivered' AND customer_id IS NOT NULL GROUP BY customer_id);
