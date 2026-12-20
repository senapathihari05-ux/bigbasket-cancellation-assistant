-- 06_never_ordered.sql : customers who never placed an order.
-- Wrong: orders.customer_id holds NULL for unregistered buyers. NOT IN against a
-- list that contains a NULL is never true, so this returns 0.
SELECT COUNT(*) AS not_in_count
FROM customers WHERE customer_id NOT IN (SELECT customer_id FROM orders);
-- Why it differs: x NOT IN (1, 2, NULL) evaluates to UNKNOWN for every x not in the list,
-- and WHERE keeps only TRUE rows.
-- Correct:
SELECT COUNT(*) AS corrected_count
FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id=c.customer_id);
