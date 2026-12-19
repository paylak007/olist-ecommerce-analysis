-- Olist E-commerce Analysis (SQLite)
-- Author: Paylak Janamyan
-- Tables: customers, orders, order_items, order_payments, order_reviews, products, sellers, geolocation
-- Analysis window: 2017-01 to 2018-08; revenue/delivery analysis uses only delivered orders.


-- ============================================================
-- 1. DATA QUALITY
-- ============================================================

-- 1.1 Order status distribution
SELECT order_status, COUNT(*) AS cnt
FROM orders
GROUP BY order_status
ORDER BY cnt DESC;

-- 1.2 customer_id is per order; customer_unique_id identifies a person
SELECT COUNT(*) AS rows_total,
       COUNT(DISTINCT customer_id) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- 1.3 Date range of orders
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- 1.4 Delivered orders without a delivery date
SELECT COUNT(*) AS suspicious
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 1.5 Duplicate order_id
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicates
FROM orders;

-- 1.6 Delivery date earlier than purchase date
SELECT COUNT(*) AS bad_dates
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- 1.7 Orders without items
SELECT COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL;

-- 1.8 Orders without items, by status
SELECT o.order_status, COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;


-- ============================================================
-- 2. MONTHLY TREND (orders and revenue, BRL)
-- ============================================================
SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.price), 0) AS revenue
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;


-- ============================================================
-- 3. DELIVERY PERFORMANCE (average days and % late, by month)
-- ============================================================
SELECT strftime('%Y-%m', order_purchase_timestamp) AS month,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(julianday(order_delivered_customer_date)
               - julianday(order_purchase_timestamp)), 1) AS avg_days,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01'
GROUP BY month
ORDER BY month;


-- ============================================================
-- 4. DELIVERY vs REVIEW SCORE
-- ============================================================
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'late' ELSE 'on_time' END AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;


-- ============================================================
-- 5. RETENTION (one-time vs repeat customers)
-- ============================================================
WITH customer_orders AS (
    SELECT cu.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS n_orders
    FROM orders o
    JOIN customers cu ON o.customer_id = cu.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY cu.customer_unique_id
)
SELECT CASE WHEN n_orders = 1 THEN '1 order' ELSE '2+ orders' END AS segment,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM customer_orders
GROUP BY segment;