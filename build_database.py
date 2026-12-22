
"""
Turn data/online_retail.csv into retail.db, the SQLite database every query runs on.

Two objects are created:

  transactions  every row exactly as it arrived. The cancellation query reads this
                table, because cancellations are rows we must not throw away.
  sales         a VIEW of the rows that represent a real sale of a real product to
                an identified customer. Every other query reads this view.

Nothing is deleted from transactions, so the cleaning stays auditable and can be
changed in one place. The rules and the reason for each one are in README.md.

Usage:
    python data/download_data.py     # once, to get the CSV
    python build_database.py
"""

import csv
import sqlite3
from pathlib import Path

HERE = Path(__file__).resolve().parent
CSV = HERE / "data" / "online_retail.csv"
DB = HERE / "retail.db"

SCHEMA = """
DROP VIEW IF EXISTS sales;
DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions (
    invoice_no   TEXT,
    stock_code   TEXT,
    description  TEXT,
    quantity     INTEGER,
    invoice_date TEXT,      -- ISO 8601, e.g. 2010-12-01 08:26:00
    unit_price   REAL,
    customer_id  TEXT,      -- NULL for guest checkouts
    country      TEXT,
    line_revenue REAL       -- quantity * unit_price
);

CREATE VIEW sales AS
SELECT *
FROM transactions
WHERE invoice_no  NOT LIKE 'C%'      -- 'C' prefix marks a cancellation
  AND quantity    > 0                -- positive units only
  AND unit_price  > 0                -- free samples and price errors removed
  AND customer_id IS NOT NULL        -- guest checkouts cannot be attributed
  AND description IS NOT NULL;       -- a product we cannot name is not a product
"""

INDEXES = """
CREATE INDEX IF NOT EXISTS ix_transactions_date     ON transactions(invoice_date);
CREATE INDEX IF NOT EXISTS ix_transactions_customer ON transactions(customer_id);
CREATE INDEX IF NOT EXISTS ix_transactions_invoice  ON transactions(invoice_no);
CREATE INDEX IF NOT EXISTS ix_transactions_stock    ON transactions(stock_code);
"""

EXPECTED = ["InvoiceNo", "StockCode", "Description", "Quantity",
            "InvoiceDate", "UnitPrice", "CustomerID", "Country"]


def main() -> None:
    if not CSV.exists():
        raise SystemExit(f"{CSV} not found. Run: python data/download_data.py")

    if DB.exists():
        DB.unlink()

    con = sqlite3.connect(DB)
    cur = con.cursor()
    cur.executescript(SCHEMA)

    skipped = 0
    with CSV.open(newline="", encoding="utf-8") as fh:
        reader = csv.reader(fh)
        header = next(reader)
        if header[: len(EXPECTED)] != EXPECTED:
            raise SystemExit(f"unexpected columns: {header}")

        batch = []
        for parts in reader:
            if len(parts) != 8:
                skipped += 1
                continue
            invoice, stock, desc, qty, date, price, cust, country = parts
            try:
                qty_i = int(float(qty))
                price_f = float(price)
            except ValueError:
                skipped += 1
                continue
            batch.append((
                invoice, stock, desc, qty_i, date, price_f,
                cust or None, country, round(qty_i * price_f, 2),
            ))
            if len(batch) >= 100_000:
                cur.executemany("INSERT INTO transactions VALUES (?,?,?,?,?,?,?,?,?)", batch)
                batch = []
        if batch:
            cur.executemany("INSERT INTO transactions VALUES (?,?,?,?,?,?,?,?,?)", batch)

    cur.executescript(INDEXES)
    con.commit()

    total = cur.execute("SELECT COUNT(*) FROM transactions").fetchone()[0]
    kept = cur.execute("SELECT COUNT(*) FROM sales").fetchone()[0]
    lo, hi = cur.execute("SELECT MIN(invoice_date), MAX(invoice_date) FROM sales").fetchone()
    print(f"transactions : {total:,}   (rows skipped while reading: {skipped})")
    print(f"sales view   : {kept:,}   ({kept / total:.1%} of rows kept)")
    print(f"date range   : {lo} to {hi}")
    print(f"database     : {DB}")
    con.close()


if __name__ == "__main__":
    main()
