SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       COUNT(DISTINCT i.order_id) AS orders,
       ROUND(SUM(i.price)::numeric, 0) AS revenue,
       ROUND(100.0 * SUM(i.price)::numeric
             / SUM(SUM(i.price)::numeric) OVER (), 1) AS revenue_pct,
       ROUND(AVG(r.score)::numeric, 2) AS avg_review
FROM order_items i
JOIN orders o ON o.order_id = i.order_id AND o.order_status = 'delivered'
JOIN products p ON p.product_id = i.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
LEFT JOIN (SELECT order_id, AVG(review_score) AS score
           FROM order_reviews GROUP BY order_id) r
       ON r.order_id = i.order_id
GROUP BY 1
ORDER BY revenue DESC
LIMIT 10;