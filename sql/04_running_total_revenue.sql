-- Q: How does daily revenue accumulate over the year, and which days are noise?
-- Why: a running total answers "are we ahead of last month" without waiting for
--      the month to close, and the 7-day moving average is what you would
--      actually put on a slide because daily retail revenue swings on weekends.
-- Reads: sales

WITH daily AS (
    SELECT date(invoice_date)      AS day,
           SUM(line_revenue)       AS revenue,
           COUNT(DISTINCT invoice_no) AS orders
    FROM sales
    GROUP BY day
)
SELECT day,
       ROUND(revenue, 2)                                                          AS revenue,
       orders,
       ROUND(SUM(revenue) OVER (ORDER BY day), 2)                                 AS running_total,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY day)
                   / SUM(revenue) OVER (), 2)                                     AS pct_of_year_to_date,
       ROUND(AVG(revenue) OVER (ORDER BY day
                                ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2)     AS revenue_7day_avg
FROM daily
ORDER BY day;
