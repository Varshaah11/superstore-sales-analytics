"""Load the Tableau Sample - Superstore workbook into a SQLite database.

Usage:
    pip install pandas xlrd
    python scripts/load_superstore.py path/to/sample_-_superstore.xls superstore.db

Creates:
    Orders_raw  - the Orders sheet exactly as published (10,194 rows)
    Orders      - Orders_raw minus the 2 exact duplicate lines (10,192 rows);
                  all SQL in this repo queries this table
    Returns     - returned orders (296 rows)
    People      - regional manager per region (4 rows)
Dates are stored as ISO text (YYYY-MM-DD) so SQLite date functions work.
"""
import sqlite3
import sys

import pandas as pd


def main(xls_path: str, db_path: str) -> None:
    sheets = pd.read_excel(xls_path, sheet_name=None)
    orders = sheets["Orders"]
    for col in ("Order Date", "Ship Date"):
        orders[col] = pd.to_datetime(orders[col]).dt.strftime("%Y-%m-%d")
    orders["Postal Code"] = orders["Postal Code"].astype(str)

    con = sqlite3.connect(db_path)
    orders.to_sql("Orders_raw", con, if_exists="replace", index=False)
    sheets["Returns"].to_sql("Returns", con, if_exists="replace", index=False)
    sheets["People"].to_sql("People", con, if_exists="replace", index=False)

    # Remove exact duplicate lines (identical on every column except Row ID),
    # keeping the lowest Row ID - the same rule used in Power Query.
    cols = [c for c in orders.columns if c != "Row ID"]
    col_list = ", ".join(f'"{c}"' for c in cols)
    con.executescript(f"""
        DROP TABLE IF EXISTS Orders;
        CREATE TABLE Orders AS
        SELECT MIN("Row ID") AS "Row ID", {col_list}
        FROM Orders_raw
        GROUP BY {col_list};
    """)
    for t in ("Orders_raw", "Orders", "Returns", "People"):
        n = con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
        print(f"{t}: {n:,} rows")
    con.close()


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
