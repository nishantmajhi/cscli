# Course: CSC482 Geographical Information System
# Unit 3: GIS data formats and data conversion
# Parses OGC Well-Known Text (POINT, LINESTRING, POLYGON with holes,
# MULTIPOINT), converts the geometries with attributes to a GeoJSON
# FeatureCollection (json module), reads it back, converts to CSV with WKT
# geometry and computes simple measures from the parsed coordinates.
# Run: python3 gis_wkt_geojson_formats.py

import csv
import io
import json
import re

WKT_RECORDS = [
    ("Ratnapark bus stop", "POINT (85.3149 27.7052)"),
    ("Ring Road segment", "LINESTRING (85.3000 27.7400, 85.3300 27.7380, 85.3500 27.7250)"),
    ("Tundikhel", "POLYGON ((85.3130 27.7000, 85.3170 27.7000, 85.3170 27.7080, "
                  "85.3130 27.7080, 85.3130 27.7000), (85.3145 27.7030, 85.3155 27.7030, "
                  "85.3155 27.7040, 85.3145 27.7040, 85.3145 27.7030))"),
    ("ATMs", "MULTIPOINT ((85.31 27.70), (85.32 27.71))"),
]


def parse_coords(text):
    return [[float(v) for v in pair.split()] for pair in text.split(",")]


def wkt_to_geojson(wkt):
    m = re.match(r"\s*(\w+)\s*\((.*)\)\s*$", wkt, re.S)
    kind, body = m.group(1).upper(), m.group(2)
    if kind == "POINT":
        return {"type": "Point", "coordinates": parse_coords(body)[0]}
    if kind == "LINESTRING":
        return {"type": "LineString", "coordinates": parse_coords(body)}
    if kind == "POLYGON":
        rings = re.findall(r"\(([^()]*)\)", body)
        return {"type": "Polygon", "coordinates": [parse_coords(r) for r in rings]}
    if kind == "MULTIPOINT":
        return {"type": "MultiPoint", "coordinates": [parse_coords(p)[0]
                                                       for p in re.findall(r"\(([^()]*)\)", body)]}
    raise ValueError(f"unsupported WKT type {kind}")


def geojson_to_wkt(g):
    fmt = lambda c: " ".join(f"{v:g}" for v in c)
    ring = lambda cs: "(" + ", ".join(fmt(c) for c in cs) + ")"
    t = g["type"]
    if t == "Point":
        return f"POINT ({fmt(g['coordinates'])})"
    if t == "LineString":
        return "LINESTRING " + ring(g["coordinates"])
    if t == "Polygon":
        return "POLYGON (" + ", ".join(ring(r) for r in g["coordinates"]) + ")"
    return "MULTIPOINT (" + ", ".join(f"({fmt(c)})" for c in g["coordinates"]) + ")"


if __name__ == "__main__":
    fc = {"type": "FeatureCollection", "features": [
        {"type": "Feature", "properties": {"id": i + 1, "name": name},
         "geometry": wkt_to_geojson(wkt)} for i, (name, wkt) in enumerate(WKT_RECORDS)]}
    text = json.dumps(fc)
    print(f"GeoJSON FeatureCollection: {len(text)} characters; first two features:")
    for f in fc["features"][:2]:
        print("  ", json.dumps(f))
    print()

    back = json.loads(text)
    out = io.StringIO()
    w = csv.writer(out, lineterminator="\n")
    w.writerow(["id", "name", "geometry_type", "wkt"])
    for f in back["features"]:
        g = f["geometry"]
        w.writerow([f["properties"]["id"], f["properties"]["name"], g["type"], geojson_to_wkt(g)])
    print("CSV with WKT geometry column:")
    print(out.getvalue())

    poly = back["features"][2]["geometry"]["coordinates"]
    print(f"Tundikhel polygon: outer ring {len(poly[0])} vertices, {len(poly) - 1} hole(s); "
          f"bbox lon {min(c[0] for c in poly[0])}-{max(c[0] for c in poly[0])}, "
          f"lat {min(c[1] for c in poly[0])}-{max(c[1] for c in poly[0])}")
    same = all(wkt_to_geojson(geojson_to_wkt(f["geometry"])) == f["geometry"] for f in back["features"])
    print("WKT -> GeoJSON -> WKT -> GeoJSON round trip preserves geometry:", same)
