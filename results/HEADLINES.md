# Headline numbers

Every number below came out of this database when the queries last ran.

## 00_data_quality.sql

Can I trust this file before I query it?

| column | first row |
|---|---|
| rows_total | 541909 |
| invoices | 25900 |
| customers | 4372 |
| first_line | 2010-12-01 08:26:00 |
| last_line | 2011-12-09 12:50:00 |
| cancellation_rows | 9288 |
| non_positive_qty_rows | 1336 |
| zero_price_rows | 2517 |
| guest_rows | 135080 |
| guest_pct | 24.9 |
| missing_desc_rows | 0 |
| duplicate_line_rows | 10684 |
| duplicate_pct | 1.97 |
| rows_kept | 397884 |
| kept_pct | 73.4 |

_rows: 1, ran in 0.73s_

## 01_monthly_revenue.sql

How did revenue move month by month, and how big were the swings?

| column | first row |
|---|---|
| month | 2010-12 |
| month_status | full |
| orders | 1400 |
| active_customers | 885 |
| revenue | 572713.89 |
| avg_order_value | 409.08 |
| revenue_per_customer | 647.13 |
| mom_growth_pct | None |

_rows: 13, ran in 0.28s_

## 02_top_products_per_country.sql

Which products carry revenue in each country, and how concentrated is it?

| column | first row |
|---|---|
| country | Australia |
| rank_in_country | 1 |
| stock_code | 23084 |
| description | RABBIT NIGHT LIGHT |
| revenue | 3375.84 |
| units | 1884 |
| orders | 6 |
| pct_of_country_revenue | 2.4 |
| distinct_products | 598 |

_rows: 30, ran in 0.72s_

## 03_cohort_retention.sql

Of the customers who first bought in a given month, how many came back,

| column | first row |
|---|---|
| cohort_month | 2010-12 |
| cohort_customers | 885 |
| month_index | 0 |
| active_customers | 885 |
| retention_pct | 100.0 |

_rows: 91, ran in 0.51s_

## 04_running_total_revenue.sql

How does daily revenue accumulate over the year, and which days are noise?

| column | first row |
|---|---|
| day | 2010-12-01 |
| revenue | 46376.49 |
| orders | 121 |
| running_total | 46376.49 |
| pct_of_year_to_date | 0.52 |
| revenue_7day_avg | 46376.49 |

_rows: 305, ran in 0.2s_

## 05_rfm_segmentation.sql

Which customer segments exist, how many customers are in each, and how much

| column | first row |
|---|---|
| segment | Champions |
| customers | 1006 |
| pct_of_customers | 23.2 |
| avg_recency_days | 13.0 |
| avg_orders | 10.7 |
| avg_spend | 5827.24 |
| segment_revenue | 5862201.62 |
| pct_of_revenue | 65.8 |

_rows: 8, ran in 0.17s_

## 06_customer_value_deciles.sql

How is customer value distributed, and what does the top tenth of customers

| column | first row |
|---|---|
| value_decile | 1 |
| customers | 434 |
| min_revenue | 3.75 |
| max_revenue | 156.58 |
| avg_revenue | 106.22 |
| decile_revenue | 46100.74 |
| pct_of_total_revenue | 0.5 |
| avg_orders | 1.1 |
| avg_lifespan_days | 8.0 |

_rows: 10, ran in 0.2s_

## 07_repeat_purchase_rate.sql

What share of customers ever place a second order, and does that differ by

| column | first row |
|---|---|
| cohort_month | 2010-12 |
| customers | 885 |
| repeat_customers | 774 |
| repeat_rate_pct | 87.5 |
| avg_orders_per_customer | 9.4 |
| customers_with_5plus_orders | 508 |

_rows: 13, ran in 0.25s_

## 08_recency_bands_at_risk.sql

How much revenue sits with customers who have gone quiet, and for how long?

| column | first row |
|---|---|
| recency_band | 1. active (0-30 days) |
| customers | 1628 |
| pct_of_customers | 37.5 |
| lifetime_revenue | 6237842.63 |
| pct_of_revenue | 70.0 |
| avg_revenue | 3831.6 |
| avg_orders | 7.3 |
| avg_days_since_last_order | 14.0 |

_rows: 4, ran in 0.16s_

## 09_order_value_distribution.sql

What do orders actually look like - how many are small, and where does the

| column | first row |
|---|---|
| order_value_band | 1. under 20 |
| orders | 546 |
| pct_of_orders | 2.9 |
| revenue | 6211.51 |
| pct_of_revenue | 0.1 |
| avg_order_value | 11.38 |
| avg_lines_per_order | 1.7 |

_rows: 6, ran in 0.16s_

## 10_market_basket_pairs.sql

Which products are bought together often enough to be worth bundling?

| column | first row |
|---|---|
| product_a | 22386 |
| product_a_name | JUMBO BAG PINK POLKADOT |
| product_a_invoices | 871 |
| product_b | 85099B |
| product_b_name | JUMBO BAG RED RETROSPOT |
| product_b_invoices | 1600 |
| times_bought_together | 546 |
| pct_of_a_baskets_with_b | 62.7 |
| pct_of_b_baskets_with_a | 34.1 |

_rows: 25, ran in 7.07s_

## 11_when_do_orders_happen.sql

When during the week and the day does the money actually come in?

| column | first row |
|---|---|
| weekday | 1. Sunday |
| hour_of_day | 9 |
| order_lines | 25 |
| revenue | 778.8 |
| pct_of_revenue | 0.01 |

_rows: 73, ran in 0.31s_

## 12_cancellations_and_returns.sql

How much of what we sell comes back, and is it getting worse?

| column | first row |
|---|---|
| month | 2010-12 |
| sale_lines | 41480 |
| cancellation_lines | 728 |
| cancellation_rate_pct | 1.76 |
| sold_value | 823746.14 |
| cancelled_value | 74789.12 |
| value_cancelled_pct | 9.08 |

_rows: 13, ran in 0.32s_

## 13_new_vs_returning_revenue.sql

How much of each month's revenue comes from new customers versus repeat ones?

| column | first row |
|---|---|
| month | 2010-12 |
| new_customer_revenue | 572713.89 |
| returning_customer_revenue | 0.0 |
| new_pct | 100.0 |
| returning_pct | 0.0 |

_rows: 13, ran in 0.56s_

## 14_customer_concentration.sql

How concentrated is revenue across customers - does the 80/20 rule hold?

| column | first row |
|---|---|
| percentile_from_top | 1 |
| customers | 44 |
| revenue | 2851548.57 |
| pct_of_revenue | 32.0 |
| cumulative_pct_of_revenue | 32.0 |

_rows: 20, ran in 0.09s_

## 15_country_performance.sql

Which markets are worth the postage, and where is revenue concentrated?

| column | first row |
|---|---|
| revenue_rank | 1 |
| country | United Kingdom |
| revenue | 7308391.55 |
| pct_of_revenue | 82.01 |
| orders | 16646 |
| customers | 3920 |
| pct_of_customers | 90.36 |
| avg_order_value | 439.05 |
| revenue_per_customer | 1864.39 |
| revenue_share_to_customer_share | 0.91 |

_rows: 20, ran in 0.36s_

