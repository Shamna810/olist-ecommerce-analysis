
CREATE VIEW delivered_orders AS
SELECT *,
       order_delivered_customer_date::date
         - order_estimated_delivery_date::date AS days_late
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

CREATE VIEW rfm_segments AS
WITH customer_totals AS (
    SELECT c.customer_unique_id,
           MAX(o.order_purchase_timestamp) AS last_order,
           SUM(p.payment_value) AS monetary
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN order_payments p ON p.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY last_order) AS r_score,
           NTILE(4) OVER (ORDER BY monetary) AS m_score
    FROM customer_totals
)
SELECT customer_unique_id, monetary,
       CASE
         WHEN r_score >= 3 AND m_score >= 3 THEN 'Champions'
         WHEN r_score >= 3 AND m_score <= 2 THEN 'Recent low spenders'
         WHEN r_score <= 2 AND m_score >= 3 THEN 'At risk big spenders'
         ELSE 'Lost low value'
       END AS segment
FROM scored;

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