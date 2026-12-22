-- Q: Of the customers who first bought in a given month, how many came back,
--    and in which month after that?
-- Why: retention is the number that tells you whether growth is real or just
--      acquisition. A cohort table is also the cleanest way to show you can
--      handle date arithmetic and self-joins without a BI tool.
-- Reads: sales
-- How it works: a customer's cohort is the month of their FIRST order. For every
--      later order we count the number of months between the two, so column
--      month_index = 0 is the cohort month itself.

WITH first_purchase AS (
    SELECT customer_id,
           MIN(strftime('%Y-%m', invoice_date)) AS cohort_month
    FROM sales
    GROUP BY customer_id
),
activity AS (
    SELECT s.customer_id,
           f.cohort_month,
           (CAST(strftime('%Y', s.invoice_date) AS INTEGER) * 12
            + CAST(strftime('%m', s.invoice_date) AS INTEGER))
         - (CAST(substr(f.cohort_month, 1, 4) AS INTEGER) * 12
            + CAST(substr(f.cohort_month, 6, 2) AS INTEGER)) AS month_index
    FROM sales s
    JOIN first_purchase f ON f.customer_id = s.customer_id
    GROUP BY s.customer_id, f.cohort_month, month_index
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS cohort_customers
    FROM first_purchase
    GROUP BY cohort_month
)
SELECT a.cohort_month,
       cs.cohort_customers,
       a.month_index,
       COUNT(DISTINCT a.customer_id)                                       AS active_customers,
       ROUND(100.0 * COUNT(DISTINCT a.customer_id) / cs.cohort_customers, 1) AS retention_pct
FROM activity a
JOIN cohort_size cs ON cs.cohort_month = a.cohort_month
GROUP BY a.cohort_month, a.month_index
ORDER BY a.cohort_month, a.month_index;
