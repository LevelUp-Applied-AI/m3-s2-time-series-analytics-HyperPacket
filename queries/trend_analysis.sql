WITH daily_metrics AS (
    SELECT 
        o.order_date,
        SUM(oi.quantity * oi.unit_price) AS daily_revenue,
        COUNT(DISTINCT o.order_id) AS daily_order_count
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_date
)
SELECT 
    order_date,
    daily_revenue,
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS ma_7_revenue,
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ), 2) AS ma_30_revenue,
    daily_order_count,
    ROUND(AVG(daily_order_count) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS ma_7_order_count
FROM daily_metrics
ORDER BY order_date;
