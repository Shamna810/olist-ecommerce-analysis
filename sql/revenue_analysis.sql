SELECT CASE WHEN d.days_late > 0 THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(DISTINCT d.order_id) AS orders,
       ROUND(SUM(i.price)::numeric, 0) AS revenue,
       ROUND(AVG(i.freight_value)::numeric, 2) AS avg_freight
FROM delivered_orders d
JOIN order_items i ON i.order_id = d.order_id
GROUP BY 1;