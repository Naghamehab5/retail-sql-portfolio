-- Q: How much of each month's revenue comes from new customers versus repeat ones?
-- Why: this is the chart that answers "is this business growing or just buying
--      customers". If returning revenue is flat while new revenue grows, the
--      acquisition spend is running on a treadmill.
-- Reads: sales
-- Note: a customer is "new" in the month of their first order and "returning" in
--       every month after that, which is why the two columns always add up to
--       the month's total.

WITH first_purchase AS (
    SELECT customer_id,
           MIN(strftime('%Y-%m', invoice_date)) AS cohort_month
    FROM sales
    GROUP BY customer_id
),
labelled AS (
    SELECT s.line_revenue,
           strftime('%Y-%m', s.invoice_date) AS month,
           CASE WHEN strftime('%Y-%m', s.invoice_date) = f.cohort_month
                THEN 'new' ELSE 'returning' END AS customer_type
    FROM sales s
    JOIN first_purchase f ON f.customer_id = s.customer_id
)
SELECT month,
       ROUND(SUM(CASE WHEN customer_type = 'new' THEN line_revenue ELSE 0 END), 2)
                                                                             AS new_customer_revenue,
       ROUND(SUM(CASE WHEN customer_type = 'returning' THEN line_revenue ELSE 0 END), 2)
                                                                             AS returning_customer_revenue,
       ROUND(100.0 * SUM(CASE WHEN customer_type = 'new' THEN line_revenue ELSE 0 END)
                   / SUM(line_revenue), 1)                                   AS new_pct,
       ROUND(100.0 * SUM(CASE WHEN customer_type = 'returning' THEN line_revenue ELSE 0 END)
                   / SUM(line_revenue), 1)                                   AS returning_pct
FROM labelled
GROUP BY month
ORDER BY month;
