WITH monthly_metrics AS (
    SELECT 
        DATE_TRUNC('month', o.order_date) AS order_month,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        COUNT(DISTINCT o.order_id) AS order_volume
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_date)
),
monthly_growth AS (
    SELECT 
        order_month,
        revenue,
        order_volume,
        LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
        LAG(order_volume) OVER (ORDER BY order_month) AS prev_month_volume
    FROM monthly_metrics
),
quarterly_metrics AS (
    SELECT 
        DATE_TRUNC('quarter', order_month) AS order_quarter,
        SUM(revenue) AS revenue
    FROM monthly_metrics
    GROUP BY DATE_TRUNC('quarter', order_month)
),
quarterly_growth AS (
    SELECT 
        order_quarter,
        revenue AS quarterly_revenue,
        LAG(revenue) OVER (ORDER BY order_quarter) AS prev_quarter_revenue
    FROM quarterly_metrics
)
SELECT 
    TO_CHAR(m.order_month, 'YYYY-MM') AS month,
    m.revenue AS monthly_revenue,
    ROUND((m.revenue - m.prev_month_revenue) / m.prev_month_revenue * 100, 2) AS mom_revenue_growth_pct,
    m.order_volume,
    ROUND((m.order_volume - m.prev_month_volume)::numeric / m.prev_month_volume * 100, 2) AS mom_volume_growth_pct,
    q.quarterly_revenue,
    ROUND((q.quarterly_revenue - q.prev_quarter_revenue) / q.prev_quarter_revenue * 100, 2) AS qoq_revenue_growth_pct
FROM monthly_growth m
LEFT JOIN quarterly_growth q ON m.order_month = q.order_quarter
ORDER BY m.order_month;
