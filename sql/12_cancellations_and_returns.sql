-- Q: How much of what we sell comes back, and is it getting worse?
-- Why: cancellations are revenue that looked real for a week. A rising rate is
--      usually a stock or a delivery problem, and nobody notices it without a
--      monthly view. This is the one query that reads the RAW table, because
--      cancellations are exactly the rows the sales view throws away.
-- Reads: transactions

WITH monthly AS (
    SELECT strftime('%Y-%m', invoice_date) AS month,
           SUM(CASE WHEN invoice_no LIKE 'C%' THEN 1 ELSE 0 END)                   AS cancellation_lines,
           SUM(CASE WHEN invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
                    THEN 1 ELSE 0 END)                                             AS sale_lines,
           SUM(CASE WHEN invoice_no LIKE 'C%' THEN ABS(quantity * unit_price) ELSE 0 END)
                                                                                   AS cancelled_value,
           SUM(CASE WHEN invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
                    THEN quantity * unit_price ELSE 0 END)                         AS sold_value
    FROM transactions
    GROUP BY month
)
SELECT month,
       sale_lines,
       cancellation_lines,
       ROUND(100.0 * cancellation_lines / sale_lines, 2)                           AS cancellation_rate_pct,
       ROUND(sold_value, 2)                                                        AS sold_value,
       ROUND(cancelled_value, 2)                                                   AS cancelled_value,
       ROUND(100.0 * cancelled_value / sold_value, 2)                              AS value_cancelled_pct
FROM monthly
ORDER BY month;
