USE quick_commerce;

-- 1. Cleaning: standardise city names
UPDATE customers SET city = CASE city
  WHEN 'delhi' THEN 'Delhi' WHEN 'noida' THEN 'Noida'
  WHEN 'gurugram' THEN 'Gurugram' WHEN 'ghaziabad' THEN 'Ghaziabad'
  ELSE city END
WHERE customer_id > 0;

-- 2. Cleaning: keep one copy of each order
DROP TABLE IF EXISTS orders_clean;
CREATE TABLE orders_clean AS SELECT DISTINCT * FROM orders;

-- 3. Cancellation rate by store
SELECT s.store_name, s.city, COUNT(*) AS total_orders,
       ROUND(100 * SUM(o.status = 'Cancelled') / COUNT(*), 2) AS cancel_rate_pct
FROM orders_clean o JOIN stores s ON o.store_id = s.store_id
GROUP BY s.store_name, s.city
ORDER BY cancel_rate_pct DESC;

-- 4. Late rate by store
SELECT s.store_name, COUNT(*) AS delivered_orders,
       ROUND(AVG(d.actual_mins), 1) AS avg_mins,
       ROUND(100 * SUM(d.actual_mins > d.promised_mins) / COUNT(*), 2) AS late_rate_pct
FROM orders_clean o
JOIN deliveries d ON o.order_id = d.order_id
JOIN stores s ON o.store_id = s.store_id
WHERE o.status = 'Delivered' AND d.actual_mins IS NOT NULL
GROUP BY s.store_name
ORDER BY late_rate_pct DESC;

-- 5. Late rate by hour
SELECT HOUR(o.order_time) AS order_hour, COUNT(*) AS delivered_orders,
       ROUND(100 * SUM(d.actual_mins > d.promised_mins) / COUNT(*), 2) AS late_rate_pct
FROM orders_clean o JOIN deliveries d ON o.order_id = d.order_id
WHERE o.status = 'Delivered' AND d.actual_mins IS NOT NULL
GROUP BY order_hour
ORDER BY order_hour;

-- 6. Cancellation reasons and lost gross value
WITH order_value AS (
  SELECT i.order_id, SUM(i.quantity * p.price) AS value
  FROM order_items i JOIN products p ON i.product_id = p.product_id
  GROUP BY i.order_id
)
SELECT d.cancel_reason, COUNT(*) AS cancelled_orders,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
       SUM(v.value) AS lost_value
FROM orders_clean o
JOIN deliveries d ON o.order_id = d.order_id
JOIN order_value v ON o.order_id = v.order_id
WHERE o.status = 'Cancelled'
GROUP BY d.cancel_reason
ORDER BY cancelled_orders DESC;

-- 7. Repeat purchases by first-order experience
WITH ranked AS (
  SELECT order_id, customer_id, order_time, status,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_time) AS order_no,
         COUNT(*) OVER (PARTITION BY customer_id) AS total_orders
  FROM orders_clean
)
SELECT CASE WHEN r.status = 'Cancelled' THEN 'Cancelled'
            WHEN d.actual_mins > d.promised_mins THEN 'Late'
            ELSE 'On time' END AS first_order_experience,
       COUNT(*) AS customers,
       ROUND(100 * SUM(r.total_orders > 1) / COUNT(*), 2) AS repeat_rate_pct,
       ROUND(AVG(r.total_orders), 2) AS avg_orders
FROM ranked r JOIN deliveries d ON r.order_id = d.order_id
WHERE r.order_no = 1 AND r.order_time < '2026-10-01'
  AND (r.status = 'Cancelled' OR d.actual_mins IS NOT NULL)
GROUP BY first_order_experience;
