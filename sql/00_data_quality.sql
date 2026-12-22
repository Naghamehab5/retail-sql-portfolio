-- Q: Can I trust this file before I query it?
-- Why: every number later in this repo depends on knowing how much of the file
--      is guest checkout, cancellations, zero prices and duplicate lines. Doing
--      this first is the difference between a clean analysis and a lucky one.
-- Reads: transactions (the raw table), sales (the cleaned view)

WITH totals AS (
    SELECT COUNT(*)                     AS rows_total,
           COUNT(DISTINCT invoice_no)   AS invoices,
           COUNT(DISTINCT customer_id)  AS customers,
           MIN(invoice_date)            AS first_line,
           MAX(invoice_date)            AS last_line
    FROM transactions
),
flags AS (
    SELECT SUM(CASE WHEN invoice_no LIKE 'C%' THEN 1 ELSE 0 END)              AS cancellation_rows,
           SUM(CASE WHEN quantity <= 0 AND invoice_no NOT LIKE 'C%' THEN 1 ELSE 0 END)
                                                                             AS non_positive_qty_rows,
           SUM(CASE WHEN unit_price <= 0 THEN 1 ELSE 0 END)                   AS zero_price_rows,
           SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)               AS guest_rows,
           SUM(CASE WHEN description IS NULL THEN 1 ELSE 0 END)               AS missing_desc_rows,
           COUNT(*) - COUNT(DISTINCT invoice_no || '|' || stock_code)         AS duplicate_line_rows
    FROM transactions
)
SELECT t.rows_total,
       t.invoices,
       t.customers,
       t.first_line,
       t.last_line,
       f.cancellation_rows,
       f.non_positive_qty_rows,
       f.zero_price_rows,
       f.guest_rows,
       ROUND(100.0 * f.guest_rows / t.rows_total, 1)                          AS guest_pct,
       f.missing_desc_rows,
       f.duplicate_line_rows,
       ROUND(100.0 * f.duplicate_line_rows / t.rows_total, 2)                 AS duplicate_pct,
       (SELECT COUNT(*) FROM sales)                                           AS rows_kept,
       ROUND(100.0 * (SELECT COUNT(*) FROM sales) / t.rows_total, 1)          AS kept_pct
FROM totals t, flags f;
