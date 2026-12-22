-- Q: Which products are bought together often enough to be worth bundling?
-- Why: a self-join on the basket is the smallest useful version of market-basket
--      analysis, and it is the query that turns a transaction table into a
--      merchandising decision.
-- Reads: sales
-- How it works: reduce to one row per invoice per product, pair each product with
--      every other product in the same invoice (stock_code < stock_code stops the
--      pair being counted twice and stops a product pairing with itself), count
--      the pairs, then divide by how often each product appears at all.
-- Note: this is the slowest query in the repo (about 10 seconds) because the
--      self-join produces several million candidate pairs before grouping.

WITH basket AS (
    SELECT DISTINCT invoice_no, stock_code FROM sales
),
pairs AS (
    SELECT a.stock_code AS product_a,
           b.stock_code AS product_b,
           COUNT(*)     AS times_bought_together
    FROM basket a
    JOIN basket b
      ON a.invoice_no = b.invoice_no
     AND a.stock_code < b.stock_code
    GROUP BY a.stock_code, b.stock_code
),
product_stats AS (
    SELECT stock_code,
           MAX(description)              AS description,
           COUNT(DISTINCT invoice_no)    AS invoices
    FROM sales
    GROUP BY stock_code
)
SELECT p.product_a,
       pa.description                      AS product_a_name,
       pa.invoices                         AS product_a_invoices,
       p.product_b,
       pb.description                      AS product_b_name,
       pb.invoices                         AS product_b_invoices,
       p.times_bought_together,
       ROUND(100.0 * p.times_bought_together / pa.invoices, 1) AS pct_of_a_baskets_with_b,
       ROUND(100.0 * p.times_bought_together / pb.invoices, 1) AS pct_of_b_baskets_with_a
FROM pairs p
JOIN product_stats pa ON pa.stock_code = p.product_a
JOIN product_stats pb ON pb.stock_code = p.product_b
ORDER BY p.times_bought_together DESC
LIMIT 25;
