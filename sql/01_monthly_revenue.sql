-- Q: How did revenue move month by month, and how big were the swings?
-- Why: the first chart any retail team asks for. It sets the baseline for every
--      other number here, and it shows the seasonality that makes a naive
--      month-on-month comparison misleading.
-- Reads: sales
-- Note: the final month is partial (the file stops on 9 Dec 2011), so its growth
--       figure is not comparable with the others. month_status says which is which.

WITH monthly AS (
    SELECT strftime('%Y-%m', invoice_date)   AS month,
           COUNT(DISTINCT invoice_no)        AS orders,
           COUNT(DISTINCT customer_id)       AS active_customers,
           SUM(line_revenue)                 AS revenue
    FROM sales
    GROUP BY month
),
bounded AS (
    SELECT MIN(month) AS first_month, MAX(month) AS last_month FROM monthly
)
SELECT m.month,
       CASE WHEN m.month = b.last_month THEN 'partial' ELSE 'full' END      AS month_status,
       m.orders,
       m.active_customers,
       ROUND(m.revenue, 2)                                                  AS revenue,
       ROUND(m.revenue / m.orders, 2)                                       AS avg_order_value,
       ROUND(m.revenue / m.active_customers, 2)                             AS revenue_per_customer,
       ROUND(100.0 * (m.revenue - LAG(m.revenue) OVER (ORDER BY m.month))
                   / LAG(m.revenue) OVER (ORDER BY m.month), 1)             AS mom_growth_pct
FROM monthly m
CROSS JOIN bounded b
ORDER BY m.month;
