WITH reviews AS (
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT CASE WHEN d.days_late > 0 THEN 'Late'
            ELSE 'On time' END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(r.score), 2) AS avg_score,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.score <= 2) / COUNT(*), 1)
           AS bad_review_pct
FROM delivered_orders d
JOIN reviews r ON r.order_id = d.order_id
GROUP BY 1;