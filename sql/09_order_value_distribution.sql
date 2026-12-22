-- Q: What do orders actually look like - how many are small, and where does the
--    revenue really come from?
-- Why: average order value hides the shape. If 40% of orders are under 20 but
--      they carry 5% of revenue, a free-shipping threshold has an obvious target.
-- Reads: sales

WITH orders AS (
    SELECT invoice_no,
           SUM(line_revenue)            AS order_value,
           COUNT(*)                     AS lines,
           COUNT(DISTINCT stock_code)   AS products
    FROM sales
    GROUP BY invoice_no
),
bucketed AS (
    SELECT CASE
               WHEN order_value <  20  THEN '1. under 20'
               WHEN order_value <  50  THEN '2. 20 to 50'
               WHEN order_value < 100  THEN '3. 50 to 100'
               WHEN order_value < 250  THEN '4. 100 to 250'
               WHEN order_value < 500  THEN '5. 250 to 500'
               ELSE '6. 500 and over'
           END AS order_value_band,
           order_value,
           lines
    FROM orders
)
SELECT order_value_band,
       COUNT(*)                                                              AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM bucketed), 1)          AS pct_of_orders,
       ROUND(SUM(order_value), 2)                                            AS revenue,
       ROUND(100.0 * SUM(order_value) / (SELECT SUM(order_value) FROM bucketed), 1)
                                                                             AS pct_of_revenue,
       ROUND(AVG(order_value), 2)                                            AS avg_order_value,
       ROUND(AVG(lines), 1)                                                  AS avg_lines_per_order
FROM bucketed
GROUP BY order_value_band
ORDER BY order_value_band;
