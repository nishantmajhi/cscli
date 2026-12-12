# Course: CSC410 Data Warehousing and Data Mining
# Unit 1: Conceptual modelling - star schema, data mart and OLAP queries in SQL
# Creates a star schema (fact_sales + dim_date, dim_store, dim_product) in
# an in-memory SQLite database (stdlib sqlite3), loads sample rows (ETL),
# and runs roll-up, slice and ROLLUP-style subtotal queries.
# Run: python3 dm_star_schema_sqlite.py

import random
import sqlite3

SCHEMA = """
CREATE TABLE dim_date (date_key INTEGER PRIMARY KEY, day TEXT, month INTEGER,
                       quarter INTEGER, year INTEGER);
CREATE TABLE dim_store (store_key INTEGER PRIMARY KEY, city TEXT, province TEXT);
CREATE TABLE dim_product (product_key INTEGER PRIMARY KEY, name TEXT, category TEXT, price REAL);
CREATE TABLE fact_sales (date_key INTEGER REFERENCES dim_date,
                         store_key INTEGER REFERENCES dim_store,
                         product_key INTEGER REFERENCES dim_product,
                         units INTEGER, amount REAL);
"""


def load(con, seed=7):
    rng = random.Random(seed)
    stores = [(1, "Kathmandu", "Bagmati"), (2, "Pokhara", "Gandaki"), (3, "Butwal", "Lumbini")]
    products = [(1, "Noodles", "Food", 25.0), (2, "Tea", "Food", 120.0),
                (3, "Soap", "Household", 60.0), (4, "Detergent", "Household", 180.0)]
    con.executemany("INSERT INTO dim_store VALUES (?,?,?)", stores)
    con.executemany("INSERT INTO dim_product VALUES (?,?,?,?)", products)
    for m in range(1, 13):
        con.execute("INSERT INTO dim_date VALUES (?,?,?,?,?)",
                    (202400 + m, f"2024-{m:02d}-15", m, (m - 1) // 3 + 1, 2024))
    for m in range(1, 13):
        for s, *_ in stores:
            for p, _, _, price in products:
                units = rng.randint(10, 100)
                con.execute("INSERT INTO fact_sales VALUES (?,?,?,?,?)",
                            (202400 + m, s, p, units, units * price))


def show(con, title, sql):
    cur = con.execute(sql)
    cols = [d[0] for d in cur.description]
    print(f"\n{title}\n  " + " | ".join(f"{c:>12}" for c in cols))
    for row in cur:
        print("  " + " | ".join(f"{('ALL' if v is None else v):>12}" if not isinstance(v, float)
                                else f"{v:12.0f}" for v in row))


if __name__ == "__main__":
    con = sqlite3.connect(":memory:")
    con.executescript(SCHEMA)
    load(con)
    print("Fact rows:", con.execute("SELECT COUNT(*) FROM fact_sales").fetchone()[0])
    show(con, "Sales by province and quarter (roll-up of city and month):", """
        SELECT s.province, d.quarter, SUM(f.amount) AS revenue
        FROM fact_sales f JOIN dim_store s USING (store_key) JOIN dim_date d USING (date_key)
        GROUP BY s.province, d.quarter ORDER BY s.province, d.quarter""")
    show(con, "Slice category = 'Food', by city:", """
        SELECT s.city, SUM(f.units) AS units, SUM(f.amount) AS revenue
        FROM fact_sales f JOIN dim_store s USING (store_key) JOIN dim_product p USING (product_key)
        WHERE p.category = 'Food' GROUP BY s.city""")
    show(con, "Subtotals (like GROUP BY ROLLUP(category, product); ALL = subtotal):", """
        SELECT * FROM (
            SELECT p.category AS category, p.name AS product, SUM(f.amount) AS revenue
            FROM fact_sales f JOIN dim_product p USING (product_key) GROUP BY p.category, p.name
            UNION ALL
            SELECT p.category, NULL, SUM(f.amount) FROM fact_sales f
            JOIN dim_product p USING (product_key) GROUP BY p.category
            UNION ALL
            SELECT NULL, NULL, SUM(amount) FROM fact_sales)
        ORDER BY category IS NULL, category, product IS NULL, product""")
    show(con, "Data mart query for the Pokhara branch manager:", """
        SELECT d.month, SUM(f.amount) AS revenue FROM fact_sales f
        JOIN dim_date d USING (date_key) JOIN dim_store s USING (store_key)
        WHERE s.city = 'Pokhara' AND d.quarter = 1 GROUP BY d.month""")
    con.close()
