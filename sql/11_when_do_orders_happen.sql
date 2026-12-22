-- Q: When during the week and the day does the money actually come in?
-- Why: this decides when the site is staffed, when emails go out, and when a
--      warehouse shift is needed. It is also a query with a small surprise in it:
--      retail invoices are timestamped when they are raised, not when the
--      customer decided to buy, so read it as an operations pattern, not a
--      shopping-behaviour claim.
-- Reads: sales

WITH lines AS (
    SELECT CAST(strftime('%w', invoice_date) AS INTEGER) AS day_of_week,
           CAST(strftime('%H', invoice_date) AS INTEGER) AS hour_of_day,
           line_revenue
    FROM sales
)
SELECT CASE day_of_week
           WHEN 0 THEN '1. Sunday'
           WHEN 1 THEN '2. Monday'
           WHEN 2 THEN '3. Tuesday'
           WHEN 3 THEN '4. Wednesday'
           WHEN 4 THEN '5. Thursday'
           WHEN 5 THEN '6. Friday'
           ELSE '7. Saturday'
       END                                                                    AS weekday,
       hour_of_day,
       COUNT(*)                                                               AS order_lines,
       ROUND(SUM(line_revenue), 2)                                            AS revenue,
       ROUND(100.0 * SUM(line_revenue) / (SELECT SUM(line_revenue) FROM lines), 2)
                                                                              AS pct_of_revenue
FROM lines
GROUP BY day_of_week, hour_of_day
ORDER BY day_of_week, hour_of_day;
