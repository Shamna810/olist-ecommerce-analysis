WITH first_purchase AS (
    SELECT c.customer_unique_id,
           DATE_TRUNC('month', MIN(o.order_purchase_timestamp))::date AS cohort_month
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
activity AS (
    SELECT DISTINCT c.customer_unique_id,
           DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT f.cohort_month,
       COUNT(DISTINCT f.customer_unique_id) AS cohort_size,
       COUNT(DISTINCT a.customer_unique_id) FILTER (
           WHERE a.order_month = (f.cohort_month + INTERVAL '1 month')::date) AS m1,
       COUNT(DISTINCT a.customer_unique_id) FILTER (
           WHERE a.order_month = (f.cohort_month + INTERVAL '3 month')::date) AS m3,
       COUNT(DISTINCT a.customer_unique_id) FILTER (
           WHERE a.order_month = (f.cohort_month + INTERVAL '6 month')::date) AS m6
FROM first_purchase f
JOIN activity a ON a.customer_unique_id = f.customer_unique_id
WHERE f.cohort_month BETWEEN '2017-01-01' AND '2018-02-01'
GROUP BY f.cohort_month
ORDER BY f.cohort_month;