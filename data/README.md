# The data

**Dataset:** Online Retail
**Publisher:** UCI Machine Learning Repository, dataset 352
**URL:** <https://archive.ics.uci.edu/dataset/352/online+retail>
**Licence:** CC BY 4.0
**Attribution:** Daqing Chen, Sai Liang Sain, and Kun Guo, *Data Mining for the
Online Retail Industry: A Case Study of RFM Model-based Customer Segmentation
using Data Mining*, Database Marketing and Customer Strategy Management, 2012.

## What it contains

541,909 transaction lines from a UK-based, registered, non-store online retailer,
between 1 December 2010 and 9 December 2011. Many of the customers are wholesalers,
which is why order values are large and repeat rates are high.

| Column | Meaning |
|---|---|
| `InvoiceNo` | invoice number; a leading `C` marks a cancellation |
| `StockCode` | product code |
| `Description` | product name |
| `Quantity` | units on the line; negative on returns |
| `InvoiceDate` | date and time the invoice was raised |
| `UnitPrice` | price per unit in GBP |
| `CustomerID` | customer number; blank for guest checkout |
| `Country` | customer's country |

## The file

`data/online_retail.csv` is not committed: it is about 22 MB, git handles that badly,
and the licence is easier to honour when the file comes from the publisher.
`data/download_data.py` fetches it from UCI and writes it here. Every script in the
repository reads that path, with exactly the column names above.
