-- Q: How much revenue sits with customers who have gone quiet, and for how long?
-- Why: this turns "we are losing customers" into a number and a deadline. Anyone
--      past 90 days without an order is the list a win-back campaign targets, and
--      the revenue in that band is what the campaign is worth.
-- Reads: sales
-- Note: recency is measured from the day after the last line in the file, not
--       from today, for the same reason as the RFM query.

WITH ref AS (
    SELECT date(MAX(invoice_date), '+1 day') AS ref_date FROM sales
),
per_customer AS (
    SELECT customer_id,
           MAX(date(invoice_date))     AS last_order,
           COUNT(DISTINCT invoice_no)  AS orders,
           SUM(line_revenue)           AS lifetime_revenue
    FROM sales
    GROUP BY customer_id
),
tagged AS (
    SELECT p.*,
           CAST(julianday((SELECT ref_date FROM ref)) - julianday(p.last_order) AS INTEGER)
               AS days_since_last_order
    FROM per_customer p
),
banded AS (
    SELECT CASE
               WHEN days_since_last_order <= 30  THEN '1. active (0-30 days)'
               WHEN days_since_last_order <= 90  THEN '2. cooling (31-90 days)'
               WHEN days_since_last_order <= 180 THEN '3. quiet (91-180 days)'
               ELSE '4. dormant (180+ days)'
           END AS recency_band,
           days_since_last_order,
           orders,
           lifetime_revenue
    FROM tagged
)
SELECT recency_band,
       COUNT(*)                                                              AS customers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM banded), 1)            AS pct_of_customers,
       ROUND(SUM(lifetime_revenue), 2)                                       AS lifetime_revenue,
       ROUND(100.0 * SUM(lifetime_revenue) / (SELECT SUM(lifetime_revenue) FROM banded), 1)
                                                                             AS pct_of_revenue,
       ROUND(AVG(lifetime_revenue), 2)                                       AS avg_revenue,
       ROUND(AVG(orders), 1)                                                 AS avg_orders,
       ROUND(AVG(days_since_last_order), 0)                                  AS avg_days_since_last_order
FROM banded
GROUP BY recency_band
ORDER BY recency_band;
