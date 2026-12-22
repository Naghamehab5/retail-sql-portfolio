
"""
Run every .sql file in sql/ against retail.db and save what comes back.

For each file it writes:
    results/<name>.csv    the full result, ready to open in Excel
and prints the first rows to the terminal.

It also writes results/HEADLINES.md: the first row of every query, which is the
headline number each question answers with.

Usage:
    python run_all.py
"""

import csv
import sqlite3
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
DB = HERE / "retail.db"
SQL_DIR = HERE / "sql"
OUT_DIR = HERE / "results"
MAX_PRINT = 8


def question_of(sql: str) -> str:
    for line in sql.splitlines():
        if line.strip().startswith("-- Q:"):
            return line.strip().split("-- Q:", 1)[1].strip()
    return ""


def main() -> None:
    if not DB.exists():
        raise SystemExit("retail.db not found. Run: python build_database.py")
    OUT_DIR.mkdir(exist_ok=True)

    con = sqlite3.connect(DB)
    con.row_factory = sqlite3.Row
    headlines = []
    files = sorted(SQL_DIR.glob("*.sql"))
    print(f"running {len(files)} queries\n")

    for path in files:
        sql = path.read_text(encoding="utf-8")
        start = time.perf_counter()
        cur = con.execute(sql)
        rows = cur.fetchall()
        cols = [d[0] for d in cur.description]
        elapsed = time.perf_counter() - start

        out = OUT_DIR / (path.stem + ".csv")
        with out.open("w", encoding="utf-8", newline="") as fh:
            writer = csv.writer(fh)
            writer.writerow(cols)
            for r in rows:
                writer.writerow([r[c] for c in cols])

        print(f"== {path.name}   ({len(rows)} rows, {elapsed:.2f}s)")
        print("   Q: " + question_of(sql))
        print("   " + " | ".join(cols))
        for r in rows[:MAX_PRINT]:
            print("   " + " | ".join("" if r[c] is None else str(r[c]) for c in cols))
        if len(rows) > MAX_PRINT:
            print(f"   ... {len(rows) - MAX_PRINT} more rows saved in {out.name}")
        print()

        if rows:
            headlines.append({
                "file": path.name,
                "question": question_of(sql),
                "first_row": {c: rows[0][c] for c in cols},
                "rows": len(rows),
                "seconds": round(elapsed, 2),
            })

    with (OUT_DIR / "HEADLINES.md").open("w", encoding="utf-8") as fh:
        fh.write("# Headline numbers\n\n")
        fh.write("Every number below came out of this database when the queries last ran.\n\n")
        for h in headlines:
            fh.write(f"## {h['file']}\n\n{h['question']}\n\n")
            fh.write("| column | first row |\n|---|---|\n")
            for k, v in h["first_row"].items():
                fh.write(f"| {k} | {v} |\n")
            fh.write(f"\n_rows: {h['rows']}, ran in {h['seconds']}s_\n\n")

    con.close()
    print(f"wrote {len(headlines)} CSVs and results/HEADLINES.md")


if __name__ == "__main__":
    main()
