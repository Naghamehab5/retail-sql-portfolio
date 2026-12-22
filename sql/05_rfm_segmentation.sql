-- Q: Which customer segments exist, how many customers are in each, and how much
--    revenue does each one hold?
-- Why: this is the analysis behind a segmentation dashboard. Recency, frequency
--      and monetary value are scored 1-5 with NTILE, then mapped to named
--      segments so the business can act: "cannot lose them" gets a phone call,
--      "hibernating" gets an automated email.
-- Reads: sales
-- Note: the reference date is the day after the last line in the file, not today.
--       Using today's date would score every customer as inactive, because the
--       dataset ends in Dec 2011.

WITH ref AS (
    SELECT date(MAX(invoice_date), '+1 day') AS ref_date FROM sales
),
customer_rfm AS (
    SELECT s.customer_id,
           CAST(julianday((SELECT ref_date FROM ref)) - julianday(MAX(date(s.invoice_date))) AS INTEGER)
                                     AS recency_days,
           COUNT(DISTINCT s.invoice_no) AS frequency,
           SUM(s.line_revenue)          AS monetary
    FROM sales s
    GROUP BY s.customer_id
),
scored AS (
    SELECT customer_id, recency_days, frequency, monetary,
           NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,  -- 5 = bought most recently
           NTILE(5) OVER (ORDER BY frequency ASC)      AS f_score,  -- 5 = most orders
           NTILE(5) OVER (ORDER BY monetary ASC)       AS m_score   -- 5 = highest spend
    FROM customer_rfm
),
segmented AS (
    SELECT *,
           CASE
               WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
               WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal customers'
               WHEN r_score >= 4 AND f_score <= 2                 THEN 'New / promising'
               WHEN r_score  = 3 AND f_score <= 2                 THEN 'Potential loyalist'
               WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN 'Cannot lose them'
               WHEN r_score <= 2 AND f_score >= 3                 THEN 'At risk'
               WHEN r_score <= 2 AND f_score <= 2 AND m_score >= 3 THEN 'Hibernating'
               ELSE 'Lost'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*)                                                            AS customers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM scored), 1)          AS pct_of_customers,
       ROUND(AVG(recency_days), 0)                                         AS avg_recency_days,
       ROUND(AVG(frequency), 1)                                            AS avg_orders,
       ROUND(AVG(monetary), 2)                                             AS avg_spend,
       ROUND(SUM(monetary), 2)                                             AS segment_revenue,
       ROUND(100.0 * SUM(monetary) / (SELECT SUM(monetary) FROM scored), 1) AS pct_of_revenue
FROM segmented
GROUP BY segment
ORDER BY segment_revenue DESC;
