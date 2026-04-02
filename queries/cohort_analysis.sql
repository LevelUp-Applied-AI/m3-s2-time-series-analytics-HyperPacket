WITH first_purchases AS (
    SELECT 
        customer_id,
        order_date AS first_purchase_date,
        DATE_TRUNC('month', order_date) AS cohort_month,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) as rn
    FROM orders
),
cohorts AS (
    SELECT customer_id, first_purchase_date, cohort_month
    FROM first_purchases
    WHERE rn = 1
),
repeat_purchases AS (
    SELECT 
        o.customer_id,
        o.order_date,
        c.cohort_month,
        c.first_purchase_date,
        o.order_date - c.first_purchase_date AS days_since_first
    FROM orders o
    JOIN cohorts c ON o.customer_id = c.customer_id
    WHERE o.order_date > c.first_purchase_date
)
SELECT 
    TO_CHAR(c.cohort_month, 'YYYY-MM') AS cohort_month,
    COUNT(DISTINCT c.customer_id) AS cohort_size,
    COUNT(DISTINCT CASE WHEN r.days_since_first <= 30 THEN r.customer_id END) AS repeat_30_days,
    COUNT(DISTINCT CASE WHEN r.days_since_first <= 60 THEN r.customer_id END) AS repeat_60_days,
    COUNT(DISTINCT CASE WHEN r.days_since_first <= 90 THEN r.customer_id END) AS repeat_90_days,
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first <= 30 THEN r.customer_id END) * 100.0 / COUNT(DISTINCT c.customer_id), 2) AS retain_30_pct,
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first <= 60 THEN r.customer_id END) * 100.0 / COUNT(DISTINCT c.customer_id), 2) AS retain_60_pct,
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first <= 90 THEN r.customer_id END) * 100.0 / COUNT(DISTINCT c.customer_id), 2) AS retain_90_pct
FROM cohorts c
LEFT JOIN repeat_purchases r ON c.customer_id = r.customer_id
GROUP BY c.cohort_month
ORDER BY c.cohort_month;
