WITH customer_totals AS (
    SELECT c.customer_unique_id,
           MAX(o.order_purchase_timestamp) AS last_order,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(p.payment_value) AS monetary
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN order_payments p ON p.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT *,
           (SELECT MAX(order_purchase_timestamp) FROM orders)::date
             - last_order::date AS recency_days,
           NTILE(4) OVER (ORDER BY last_order) AS r_score,

           NTILE(4) OVER (ORDER BY monetary) AS m_score
    FROM customer_totals
),
segments AS (
    SELECT *,
           CASE
             WHEN r_score >= 3 AND m_score >= 3 THEN 'Champions'
             WHEN r_score >= 3 AND m_score <= 2 THEN 'Recent low spenders'
             WHEN r_score <= 2 AND m_score >= 3 THEN 'At risk big spenders'
             ELSE 'Lost low value'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(AVG(recency_days)) AS avg_recency_days,

       ROUND(AVG(monetary)::numeric, 0) AS avg_spend,
       ROUND(SUM(monetary)::numeric, 0) AS total_revenue,
       ROUND((100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER ())::numeric, 1) AS revenue_pct
FROM segments
GROUP BY segment
ORDER BY total_revenue DESC;