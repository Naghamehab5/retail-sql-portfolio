-- Q: What share of customers ever place a second order, and does that differ by
--    the month they joined?
-- Why: repeat rate is the cheapest health metric a retailer has. Split by cohort
--      it also shows whether newer cohorts are behaving worse than older ones,
--      which a single overall number would hide.
-- Reads: sales

WITH first_purchase AS (
    SELECT customer_id, MIN(strftime('%Y-%m', invoice_date)) AS cohort_month
    FROM sales
    GROUP BY customer_id
),
orders_per_customer AS (
    SELECT customer_id, COUNT(DISTINCT invoice_no) AS orders
    FROM sales
    GROUP BY customer_id
),
joined AS (
    SELECT f.cohort_month, o.orders
    FROM first_purchase f
    JOIN orders_per_customer o ON o.customer_id = f.customer_id
)
SELECT cohort_month,
       COUNT(*)                                                              AS customers,
       SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)                          AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 1)
                                                                             AS repeat_rate_pct,
       ROUND(AVG(orders), 2)                                                 AS avg_orders_per_customer,
       SUM(CASE WHEN orders >= 5 THEN 1 ELSE 0 END)                          AS customers_with_5plus_orders
FROM joined
GROUP BY cohort_month
ORDER BY cohort_month;
