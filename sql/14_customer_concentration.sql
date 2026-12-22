-- Q: How concentrated is revenue across customers - does the 80/20 rule hold?
-- Why: if the top 10% of customers carry half the revenue, then retention is a
--      different job from acquisition, and a single bad month for a handful of
--      accounts is a business risk. This query proves or disproves the folklore
--      with a number instead of a slide.
-- Reads: sales

WITH customer_value AS (
    SELECT customer_id, SUM(line_revenue) AS revenue
    FROM sales
    GROUP BY customer_id
),
percentiles AS (
    SELECT customer_id,
           revenue,
           NTILE(100) OVER (ORDER BY revenue DESC) AS percentile_from_top
    FROM customer_value
),
grouped AS (
    SELECT percentile_from_top,
           COUNT(*)     AS customers,
           SUM(revenue) AS revenue
    FROM percentiles
    GROUP BY percentile_from_top
)
SELECT percentile_from_top,
       customers,
       ROUND(revenue, 2)                                                        AS revenue,
       ROUND(100.0 * revenue / (SELECT SUM(revenue) FROM customer_value), 2)    AS pct_of_revenue,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY percentile_from_top)
                   / (SELECT SUM(revenue) FROM customer_value), 2)              AS cumulative_pct_of_revenue
FROM grouped
ORDER BY percentile_from_top
LIMIT 20;
