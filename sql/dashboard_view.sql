CREATE VIEW dashboard_orders AS
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state AS state,
       o.order_purchase_timestamp::date AS order_date,
       DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
       o.order_status,
       d.days_late,
       (d.days_late > 0) AS was_late,
       ROUND(oi.revenue::numeric, 2) AS revenue,
       ROUND(oi.freight::numeric, 2) AS freight,
       ROUND(r.score::numeric, 2) AS review_score
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN delivered_orders d ON d.order_id = o.order_id
LEFT JOIN (SELECT order_id, SUM(price) AS revenue, SUM(freight_value) AS freight
           FROM order_items GROUP BY order_id) oi ON oi.order_id = o.order_id
LEFT JOIN (SELECT order_id, AVG(review_score) AS score
           FROM order_reviews GROUP BY order_id) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered';

SELECT COUNT(*) FROM dashboard_orders;