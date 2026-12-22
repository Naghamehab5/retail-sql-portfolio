# Retail SQL portfolio: 15 business questions over 541,909 transactions

A small, runnable analytics repository. One real retail dataset, one SQLite
database, fifteen saved `.sql` files, and the answer each one gives. No
notebooks, no dashboard, no framework: just SQL that a business could act on.

**What it shows:** window functions (ranking inside a group, running totals,
NTILE), cohort and retention logic, RFM segmentation, self-joins for market
basket, and the discipline of checking the data before trusting it.

| | |
|---|---|
| Raw rows | 541,909 transaction lines |
| Rows used for customer analysis | 397,884 (73.4%) |
| Orders | 18,532 |
| Customers | 4,338 |
| Products | 3,665 |
| Markets | 37 |
| Revenue | 8,911,407.90 (GBP) |
| Period | 1 Dec 2010 to 9 Dec 2011 |

## The data

UCI Machine Learning Repository, **Online Retail** (dataset 352):
<https://archive.ics.uci.edu/dataset/352/online+retail>

One year of transactions from a UK-based online gift retailer: invoice number,
product code and description, quantity, invoice timestamp, unit price, customer
ID and country. Licence: **CC BY 4.0**, attribution to Daqing Chen, Sai Liang Sain
and Kun Guo, "Data Mining for the Online Retail Industry" (2012). The data is not
committed to this repository; `data/download_data.py` fetches it from the source.

## Requirements

- `build_database.py` and `run_all.py` use the Python standard library only, so SQLite
  is the whole runtime.
- `pandas` and `openpyxl` (`requirements.txt`) are needed by the download step alone.
- The dataset is not committed: `data/download_data.py` fetches it from UCI and writes
  `data/online_retail.csv` (~22 MB). The licence is easier to honour when the file comes
  from the publisher rather than being copied around.
- `results/` in this repository holds one CSV per query plus `HEADLINES.md`, produced by
  `run_all.py`.

## What was cleaned, and why

Nothing is deleted from the raw table. `transactions` holds every row exactly as
it arrived; `sales` is a **view** that applies five rules, so the cleaning is one
place, auditable, and reversible.

| Rule | Rows removed | Why |
|---|---|---|
| `invoice_no NOT LIKE 'C%'` | 9,288 | a `C` prefix marks a cancellation |
| `quantity > 0` | 1,336 | negative quantities are returns or stock corrections |
| `unit_price > 0` | 2,517 | free samples, manual adjustments and price errors |
| `customer_id IS NOT NULL` | 135,080 | guest checkouts cannot be attributed to a customer |
| `description IS NOT NULL` | 0 | a product with no name cannot be reported |

Guest checkouts are 24.9% of lines. They still count as revenue in the raw table,
which is why the cancellation query reads `transactions` and not `sales`: returns
have to include everything that was sold.

## The fifteen questions

Each file starts with the question it answers and why the business would ask it.

| # | File | Question | What came back |
|---|---|---|---|
| 0 | `00_data_quality.sql` | Can I trust this file? | 24.9% guest rows, 1.97% duplicate lines, 73.4% kept |
| 1 | `01_monthly_revenue.sql` | How did revenue move month by month? | 572,714 in Dec 2010 to 1,161,817 in Nov 2011; the last month is partial |
| 2 | `02_top_products_per_country.sql` | Which products carry each market? | The UK's top earner is one order of 80,995 units; the steady seller is a cake stand across 1,410 orders |
| 3 | `03_cohort_retention.sql` | Do customers who join in a month come back? | Dec 2010 cohort: 36.6% still buying one month later |
| 4 | `04_running_total_revenue.sql` | How does revenue accumulate day by day? | 305 trading days, with a 7-day average to cut the weekend noise |
| 5 | `05_rfm_segmentation.sql` | Which segments exist and what do they hold? | Champions: 23.2% of customers, 65.8% of revenue |
| 6 | `06_customer_value_deciles.sql` | How concentrated is customer value? | Top decile averages 12,623 per customer vs 106 in the bottom decile |
| 7 | `07_repeat_purchase_rate.sql` | What share of customers reorder? | 65.6% overall; 87.5% for the Dec 2010 cohort, 26.3% for Nov 2011 |
| 8 | `08_recency_bands_at_risk.sql` | How much revenue has gone quiet? | 19.8% of customers are 180+ days dormant and hold 6.2% of revenue |
| 9 | `09_order_value_distribution.sql` | What do orders look like? | 22.9% of orders are 500+ and carry 62.2% of revenue |
| 10 | `10_market_basket_pairs.sql` | What is bought together? | Two Regency teacup designs appear together in 78% of baskets |
| 11 | `11_when_do_orders_happen.sql` | When does the money come in? | Tuesday to Thursday, most at 10:00 to 14:00, and no Saturday lines at all |
| 12 | `12_cancellations_and_returns.sql` | How much comes back? | 1.3% to 2.0% of lines; value cancelled spikes to 19% in Jan 2011 |
| 13 | `13_new_vs_returning_revenue.sql` | Growth or treadmill? | New-customer revenue falls from 51.5% of the month to 12.3% by Jul 2011 |
| 14 | `14_customer_concentration.sql` | Does 80/20 hold? | The top 1% of customers (44 people) are 32% of revenue |
| 15 | `15_country_performance.sql` | Which markets are worth it? | UK is 82% of revenue; EIRE earns 43x its share of customers |

## Four findings worth saying out loud

1. **This is a wholesale-shaped business, not a consumer shop.** Average order
   value is 480.87, two thirds of customers order more than once, and 22.9% of
   orders are over 500. The right questions here are about account retention, not
   about basket upsells.
2. **Revenue is dangerously concentrated.** 44 customers carry a third of it. A
   retention programme aimed at the top decile is worth more than any acquisition
   campaign, and losing three accounts is a bad quarter.
3. **New-customer revenue shrinks all year** while total revenue grows: from 51.5%
   of January's revenue to 12.3% of July's. Growth came from existing accounts
   spending more, which is good news for retention and bad news for anyone
   planning acquisition spend on the assumption that new customers are the engine.
4. **Cancellations are small in count and expensive in value.** About 1.8% of
   lines are cancelled, but in January 2011 the cancelled value was 19% of sold
   value. Counting cancellations by line would have hidden that completely.

## Design choices, and the reason for each

- **SQLite, not Postgres or BigQuery.** The repo has to run on a laptop with no
  server and no account, and the whole point is that a reviewer can run it in
  under a minute. The SQL is standard; the only dialect-specific parts are
  `strftime` and `julianday`, which map to `date_trunc` and `DATE_DIFF` elsewhere.
- **A view instead of a cleaned table.** The cleaning rules live in one place, and
  the raw rows stay available for the questions that need them (returns).
- **`NTILE(5)` for RFM scores** rather than fixed thresholds, because the
  thresholds that make sense for a 500-order wholesaler are nonsense for a
  consumer shop. Tiles keep the segments relative to this customer base.
- **The reference date is the day after the last line in the file, not today.**
  Scoring recency against today would mark every customer in a 2011 dataset as
  dormant, which is true and useless.
- **No year-on-year growth anywhere.** The file covers about twelve months, so a
  YoY comparison has nothing to compare against. A half-year split would mostly
  measure Christmas.
- **The last month is labelled `partial`.** The data stops on 9 December 2011, so
  its -55% month-on-month figure is an artefact, not a collapse in demand.
- **The single 80,995-unit order is kept.** It is real revenue, so removing it
  would understate the year; but it makes one product the UK's top earner from a
  single invoice. Query 02 therefore shows order count next to revenue, so the
  outlier is visible instead of silently dominating the chart.

## Limits you should know before quoting a number

- Guest checkouts (24.9% of lines) are excluded from every customer-level query,
  so customer counts are of *identified* customers only.
- `invoice_date` is when the invoice was raised, not when the customer decided to
  buy. The hourly pattern is an operations pattern.
- One retailer, one country of origin, one currency, twelve months. Nothing here
  generalises to another business without re-running it.
- The dataset has no cost of goods, so "revenue" is never "profit", and no
  marketing spend, so no CAC or ROAS.

## Files

```
retail-sql-portfolio/
  README.md                  this file
  LICENSE                    MIT, for the code
  requirements.txt           pandas + openpyxl (download step only)
  build_database.py          CSV -> retail.db, and the sales view
  run_all.py                 runs every query, writes results/
  data/
    README.md                dataset provenance and licence
    download_data.py         fetches and unpacks the UCI file
  sql/                       00 to 15, one question per file
  results/                   one CSV per query, plus HEADLINES.md
```
