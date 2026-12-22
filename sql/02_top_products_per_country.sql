-- Q: Which products carry revenue in each country, and how concentrated is it?
-- Why: "top sellers overall" hides that a product can be the whole business in
--      one market and irrelevant in another. This ranks inside each country with
--      a window function, which is the pattern behind most "top N per group"
--      requests you will meet in a data-analyst job.
-- Reads: sales
-- Note: the top 10 countries by revenue only; the long tail is ~35 markets with
--       a handful of orders each, and ranking inside those answers nothing.
-- Note: POST, DOT, C2, M, S and BANK CHARGES are postage, carriage, manual
--       adjustments and fees, not products. They are excluded here because they
--       dominate the ranking in small markets and tell you nothing you can stock.
-- Note: the orders column is here on purpose. The UK's top line by revenue is one
--       invoice of 80,995 units, which is real money but is not a best seller.
--       Keeping the order count next to the revenue makes that visible instead of
--       letting a single order look like demand.

WITH country_revenue AS (
    SELECT country, SUM(line_revenue) AS revenue
    FROM sales
    GROUP BY country
),
top_countries AS (
    SELECT country FROM country_revenue ORDER BY revenue DESC LIMIT 10
),
product_country AS (
    SELECT s.country,
           s.stock_code,
           MAX(s.description)                    AS description,
           SUM(s.line_revenue)                   AS revenue,
           SUM(s.quantity)                       AS units,
           COUNT(DISTINCT s.invoice_no)          AS orders
    FROM sales s
    JOIN top_countries tc ON tc.country = s.country
    WHERE s.stock_code NOT IN ('POST', 'DOT', 'C2', 'M', 'S', 'BANK CHARGES', 'AMAZONFEE', 'CRUK')
    GROUP BY s.country, s.stock_code
),
ranked AS (
    SELECT country, stock_code, description, revenue, units, orders,
           ROW_NUMBER() OVER (PARTITION BY country ORDER BY revenue DESC)              AS rank_in_country,
           ROUND(100.0 * revenue / SUM(revenue) OVER (PARTITION BY country), 1)        AS pct_of_country_revenue,
           COUNT(*) OVER (PARTITION BY country)                                        AS distinct_products
    FROM product_country
)
SELECT country, rank_in_country, stock_code, description,
       ROUND(revenue, 2) AS revenue, units, orders,
       pct_of_country_revenue, distinct_products
FROM ranked
WHERE rank_in_country <= 3
ORDER BY country, rank_in_country;
