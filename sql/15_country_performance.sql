-- Q: Which markets are worth the postage, and where is revenue concentrated?
-- Why: the UK is most of this business, so every other market has to be judged on
--      how much it earns per customer, not on its order count. The
--      revenue_share_to_customer_share ratio is the one number that separates a
--      small high-value market from a small cheap one.
-- Reads: sales
-- Note: no year-on-year growth here on purpose. The file covers about 12 months,
--       so a YoY comparison would need data this dataset does not have; a
--       half-year split would mostly measure seasonality and the partial last
--       month. Saying that out loud is better than publishing a misleading chart.

WITH by_country AS (
    SELECT country,
           COUNT(DISTINCT invoice_no)   AS orders,
           COUNT(DISTINCT customer_id)  AS customers,
           SUM(line_revenue)            AS revenue
    FROM sales
    GROUP BY country
),
totals AS (
    SELECT SUM(line_revenue) AS all_revenue, COUNT(DISTINCT customer_id) AS all_customers FROM sales
)
SELECT RANK() OVER (ORDER BY c.revenue DESC)                                  AS revenue_rank,
       c.country,
       ROUND(c.revenue, 2)                                                    AS revenue,
       ROUND(100.0 * c.revenue / t.all_revenue, 2)                            AS pct_of_revenue,
       c.orders,
       c.customers,
       ROUND(100.0 * c.customers / t.all_customers, 2)                        AS pct_of_customers,
       ROUND(c.revenue / c.orders, 2)                                         AS avg_order_value,
       ROUND(c.revenue / c.customers, 2)                                      AS revenue_per_customer,
       ROUND((100.0 * c.revenue / t.all_revenue)
             / NULLIF(100.0 * c.customers / t.all_customers, 0), 2)           AS revenue_share_to_customer_share
FROM by_country c
CROSS JOIN totals t
ORDER BY c.revenue DESC
LIMIT 20;
