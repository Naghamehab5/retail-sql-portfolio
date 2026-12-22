-- Q: How is customer value distributed, and what does the top tenth of customers
--    actually contribute?
-- Why: the answer decides where the retention budget goes. Deciles are easier for
--      a non-analyst to read than a raw distribution, and they are a fair way to
--      compare a 1-order customer with a 100-order one.
-- Reads: sales

WITH customer_value AS (
    SELECT customer_id,
           COUNT(DISTINCT invoice_no)                                        AS orders,
           SUM(line_revenue)                                                 AS revenue,
           MIN(date(invoice_date))                                           AS first_order,
           MAX(date(invoice_date))                                           AS last_order,
           CAST(julianday(MAX(date(invoice_date))) - julianday(MIN(date(invoice_date))) AS INTEGER)
                                                                             AS lifespan_days
    FROM sales
    GROUP BY customer_id
),
deciles AS (
    SELECT *, NTILE(10) OVER (ORDER BY revenue) AS value_decile
    FROM customer_value
)
SELECT value_decile,
       COUNT(*)                                                              AS customers,
       ROUND(MIN(revenue), 2)                                                AS min_revenue,
       ROUND(MAX(revenue), 2)                                                AS max_revenue,
       ROUND(AVG(revenue), 2)                                                AS avg_revenue,
       ROUND(SUM(revenue), 2)                                                AS decile_revenue,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM customer_value), 1)
                                                                             AS pct_of_total_revenue,
       ROUND(AVG(orders), 1)                                                 AS avg_orders,
       ROUND(AVG(lifespan_days), 0)                                          AS avg_lifespan_days
FROM deciles
GROUP BY value_decile
ORDER BY value_decile;
