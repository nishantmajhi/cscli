# Course: CSC482 Geographical Information System
# Unit 1/3: DBMS, spatial and attribute data; spatial database design
# A tiny geo-database in SQLite (in memory): feature tables with geometry
# stored as WKT plus bounding-box columns, an R-tree-like bbox index
# (ordinary indexes), Python functions registered as SQL functions
# (ST_X, ST_Distance in metres), and attribute + spatial queries and joins.
# Run: python3 gis_spatial_database_sqlite.py

import math
import sqlite3


def st_x(wkt):
    return float(wkt[wkt.index("(") + 1:].split()[0])


def st_y(wkt):
    return float(wkt[wkt.index("(") + 1:].split()[1].rstrip(")"))


def st_distance_m(w1, w2):
    """Haversine distance between two POINT WKTs in metres."""
    lo1, la1, lo2, la2 = map(math.radians, (st_x(w1), st_y(w1), st_x(w2), st_y(w2)))
    a = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2
    return 2 * 6371008.8 * math.asin(math.sqrt(a))


SCHEMA = """
CREATE TABLE district(id INTEGER PRIMARY KEY, name TEXT, province INTEGER,
                      minx REAL, miny REAL, maxx REAL, maxy REAL, geom TEXT);
CREATE TABLE school(id INTEGER PRIMARY KEY, name TEXT, students INTEGER, x REAL, y REAL, geom TEXT);
CREATE INDEX school_xy ON school(x, y);
"""
DISTRICTS = [("Kathmandu", 3, 85.19, 27.62, 85.55, 27.83), ("Lalitpur", 3, 85.17, 27.35, 85.45, 27.69),
             ("Bhaktapur", 3, 85.35, 27.60, 85.53, 27.73), ("Kaski", 4, 83.70, 28.05, 84.20, 28.55)]
SCHOOLS = [("Durbar HS", 1200, 85.3157, 27.7041), ("Patan HS", 900, 85.3240, 27.6766),
           ("Bhaktapur MV", 650, 85.4298, 27.6710), ("Kirtipur SS", 480, 85.2800, 27.6780),
           ("Pokhara SS", 1100, 83.9856, 28.2096), ("Budhanilkantha", 800, 85.3620, 27.7790)]


if __name__ == "__main__":
    db = sqlite3.connect(":memory:")
    db.create_function("ST_X", 1, st_x)
    db.create_function("ST_Y", 1, st_y)
    db.create_function("ST_Distance", 2, st_distance_m)
    db.executescript(SCHEMA)
    for n, p, x0, y0, x1, y1 in DISTRICTS:
        wkt = f"POLYGON (({x0} {y0}, {x1} {y0}, {x1} {y1}, {x0} {y1}, {x0} {y0}))"
        db.execute("INSERT INTO district(name, province, minx, miny, maxx, maxy, geom) "
                   "VALUES (?,?,?,?,?,?,?)", (n, p, x0, y0, x1, y1, wkt))
    for n, s, x, y in SCHOOLS:
        db.execute("INSERT INTO school(name, students, x, y, geom) VALUES (?,?,?,?,?)",
                   (n, s, x, y, f"POINT ({x} {y})"))

    print("1. attribute query - schools with more than 800 students:")
    for row in db.execute("SELECT name, students FROM school WHERE students > 800 ORDER BY students DESC"):
        print("   ", row)
    print("\n2. spatial join - schools per district (point in bbox):")
    q = """SELECT d.name, COUNT(s.id), COALESCE(SUM(s.students), 0) FROM district d
           LEFT JOIN school s ON s.x BETWEEN d.minx AND d.maxx AND s.y BETWEEN d.miny AND d.maxy
           GROUP BY d.name ORDER BY d.name"""
    for row in db.execute(q):
        print("   ", row)
    print("   (bounding boxes overlap, so a school can fall in two districts - exact")
    print("    point-in-polygon tests follow the bbox filter in a real geo-database)")
    print("\n3. proximity - schools within 5 km of Ratnapark, using the SQL function ST_Distance:")
    here = "POINT (85.3149 27.7052)"
    for row in db.execute("SELECT name, ROUND(ST_Distance(geom, ?)) AS d FROM school "
                          "WHERE ST_Distance(geom, ?) < 5000 ORDER BY d", (here, here)):
        print("   ", row)
    print("\n4. window query using the (x, y) index:")
    plan = db.execute("EXPLAIN QUERY PLAN SELECT name FROM school WHERE x BETWEEN 85.3 AND 85.4 "
                      "AND y BETWEEN 27.6 AND 27.8").fetchall()
    rows = db.execute("SELECT name FROM school WHERE x BETWEEN 85.3 AND 85.4 AND y BETWEEN 27.6 AND 27.8").fetchall()
    print("   ", [r[0] for r in rows], "| plan:", plan[0][-1])
    db.close()
