SELECT c.customer_state AS state,
       COUNT(*) AS delivered_orders,
       COUNT(*) FILTER (WHERE d.days_late > 0) AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE d.days_late > 0) / COUNT(*), 1)
           AS late_pct
FROM delivered_orders d
JOIN customers c ON c.customer_id = d.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 200
ORDER BY late_pct DESC;