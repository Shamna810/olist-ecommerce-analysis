WITH first_orders AS (
    SELECT c.customer_unique_id,
           MIN(o.order_purchase_timestamp) AS first_order_date
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
first_order_details AS (
    SELECT f.customer_unique_id,
           o.order_id,
           (o.order_delivered_customer_date::date
             - o.order_estimated_delivery_date::date) > 0 AS was_late
    FROM first_orders f
    JOIN customers c ON c.customer_unique_id = f.customer_unique_id
    JOIN orders o ON o.customer_id = c.customer_id

                 AND o.order_purchase_timestamp = f.first_order_date
                 AND o.order_status = 'delivered'
                 AND o.order_delivered_customer_date IS NOT NULL
),
order_counts AS (
    SELECT c.customer_unique_id, COUNT(*) AS total_orders
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT CASE WHEN d.was_late THEN 'First order late'
            ELSE 'First order on time' END AS first_experience,
       COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE oc.total_orders > 1) AS returned,
       ROUND(100.0 * COUNT(*) FILTER (WHERE oc.total_orders > 1) / COUNT(*), 2)

           AS return_rate_pct
FROM first_order_details d
JOIN order_counts oc ON oc.customer_unique_id = d.customer_unique_id
GROUP BY 1;