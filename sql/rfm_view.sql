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