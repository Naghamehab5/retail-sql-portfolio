
"""
Download the raw dataset and turn it into one CSV.

Source: UCI Machine Learning Repository, "Online Retail" (dataset 352)
  https://archive.ics.uci.edu/dataset/352/online+retail
Licence: CC BY 4.0 (see data/README.md)

The repository does not ship the data itself, for two reasons:
  1. it is 541,909 rows (about 22 MB of CSV) and git is a poor fit for that;
  2. the licence asks for attribution, which is easier to keep honest when the
     file is fetched from the source on purpose.

Run this once:
    pip install -r requirements.txt
    python data/download_data.py

It writes data/online_retail.csv and prints a quick shape check.
"""

import sys
import urllib.request
import zipfile
from pathlib import Path

URL = "https://archive.ics.uci.edu/static/public/352/online+retail.zip"
HERE = Path(__file__).resolve().parent
OUT_CSV = HERE / "online_retail.csv"
ZIP_CACHE = HERE / "online_retail.zip"


def main() -> int:
    if OUT_CSV.exists():
        print(f"{OUT_CSV.name} already exists - delete it first if you want a fresh copy.")
        return 0

    if not ZIP_CACHE.exists():
        print(f"downloading {URL} ...")
        urllib.request.urlretrieve(URL, ZIP_CACHE)

    with zipfile.ZipFile(ZIP_CACHE) as zf:
        xlsx_name = [n for n in zf.namelist() if n.lower().endswith(".xlsx")][0]
        print("extracting", xlsx_name)
        zf.extract(xlsx_name, HERE)

    import pandas as pd

    xlsx_path = HERE / xlsx_name
    print("reading the workbook (this takes about 30 seconds) ...")
    df = pd.read_excel(xlsx_path, dtype={"CustomerID": "string"})
    df.to_csv(OUT_CSV, index=False)
    xlsx_path.unlink()
    ZIP_CACHE.unlink()

    print(f"wrote {OUT_CSV}  rows={len(df):,}  columns={list(df.columns)}")
    print(f"date range: {df.InvoiceDate.min()} to {df.InvoiceDate.max()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
