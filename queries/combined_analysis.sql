-- Query 1: Category revenue by month with monthly growth rate and running total
WITH monthly_category_revenue AS (
    SELECT 
        DATE_TRUNC('month', o.order_date) AS order_month,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS category_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY DATE_TRUNC('month', o.order_date), p.category
)
SELECT 
    TO_CHAR(order_month, 'YYYY-MM') AS order_month,
    category,
    category_revenue,
    LAG(category_revenue) OVER (PARTITION BY category ORDER BY order_month) AS prev_month_revenue,
    ROUND((category_revenue - LAG(category_revenue) OVER (PARTITION BY category ORDER BY order_month)) / 
          NULLIF(LAG(category_revenue) OVER (PARTITION BY category ORDER BY order_month), 0) * 100, 2) AS mom_growth_pct,
    SUM(category_revenue) OVER (PARTITION BY category ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_revenue
FROM monthly_category_revenue
ORDER BY category, order_month;

-- Query 2: Customer segment revenue with growth and percent of total monthly revenue
WITH monthly_segment_revenue AS (
    SELECT 
        DATE_TRUNC('month', o.order_date) AS order_month,
        c.segment,
        SUM(oi.quantity * oi.unit_price) AS segment_revenue
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_date), c.segment
),
segment_metrics AS (
    SELECT 
        order_month,
        segment,
        segment_revenue,
        LAG(segment_revenue) OVER (PARTITION BY segment ORDER BY order_month) AS prev_month_revenue,
        SUM(segment_revenue) OVER (PARTITION BY order_month) AS total_monthly_revenue
    FROM monthly_segment_revenue
)
SELECT 
    TO_CHAR(order_month, 'YYYY-MM') AS order_month,
    segment,
    segment_revenue,
    ROUND((segment_revenue - prev_month_revenue) / prev_month_revenue * 100, 2) AS mom_growth_pct,
    ROUND((segment_revenue / total_monthly_revenue) * 100, 2) AS pct_of_monthly_revenue
FROM segment_metrics
ORDER BY order_month, segment;
