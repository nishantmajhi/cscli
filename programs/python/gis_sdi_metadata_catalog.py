# Course: CSC482 Geographical Information System
# Unit 6: Spatial data infrastructure - metadata and clearinghouse
# A small SDI clearinghouse: datasets are described by ISO 19115-style
# metadata (title, abstract, keywords, bounding box, CRS, date, lineage,
# licence). The catalogue validates required elements, exports a record as
# XML and answers discovery queries by keyword, bounding box and date.
# Run: python3 gis_sdi_metadata_catalog.py

import xml.etree.ElementTree as ET
from datetime import date

REQUIRED = ["identifier", "title", "abstract", "keywords", "bbox", "crs", "date", "organisation", "licence"]
RECORDS = [
    dict(identifier="np-roads-2024", title="Road network of Nepal", abstract="National and feeder roads",
         keywords=["transport", "roads"], bbox=(80.0, 26.3, 88.2, 30.5), crs="EPSG:4326",
         date=date(2024, 3, 1), organisation="Department of Roads", licence="CC-BY-4.0",
         lineage="digitized from 1:25000 topographic sheets"),
    dict(identifier="ktm-landuse-2023", title="Kathmandu valley land use", abstract="Land use polygons",
         keywords=["land use", "urban"], bbox=(85.18, 27.57, 85.56, 27.82), crs="EPSG:32645",
         date=date(2023, 7, 15), organisation="KVDA", licence="CC-BY-4.0",
         lineage="classified from Sentinel-2 imagery"),
    dict(identifier="np-rivers", title="Rivers of Nepal", abstract="River centrelines",
         keywords=["hydrology", "rivers"], bbox=(80.0, 26.3, 88.2, 30.5), crs="EPSG:4326",
         date=date(2019, 1, 10), organisation="Survey Department", licence="open"),
    dict(identifier="pkr-dem", title="Pokhara DEM 30 m", abstract="Digital elevation model",
         keywords=["elevation", "terrain"], bbox=(83.8, 28.1, 84.1, 28.35), crs="EPSG:32644",
         date=date(2022, 5, 5)),                                  # incomplete on purpose
]


def validate(rec):
    return [k for k in REQUIRED if k not in rec]


def to_xml(rec):
    root = ET.Element("MD_Metadata")
    for k in ("identifier", "title", "abstract", "crs", "organisation", "licence", "lineage"):
        if k in rec:
            ET.SubElement(root, k).text = rec[k]
    ET.SubElement(root, "date").text = rec["date"].isoformat()
    kw = ET.SubElement(root, "keywords")
    for k in rec["keywords"]:
        ET.SubElement(kw, "keyword").text = k
    w, s, e, n = rec["bbox"]
    ET.SubElement(root, "EX_GeographicBoundingBox", west=str(w), south=str(s), east=str(e), north=str(n))
    return ET.tostring(root, encoding="unicode")


def search(records, keyword=None, bbox=None, after=None):
    out = []
    for r in records:
        if keyword and not any(keyword in k for k in r["keywords"] + [r["title"].lower()]):
            continue
        if bbox:
            w, s, e, n = r["bbox"]
            if w > bbox[2] or e < bbox[0] or s > bbox[3] or n < bbox[1]:     # no overlap
                continue
        if after and r["date"] < after:
            continue
        out.append(r["identifier"])
    return out


if __name__ == "__main__":
    print("metadata validation:")
    for r in RECORDS:
        missing = validate(r)
        print(f"  {r['identifier']:18} {'complete' if not missing else 'missing ' + ', '.join(missing)}")
    print("\nXML export of one record:")
    print(" ", to_xml(RECORDS[1]))
    ktm_box = (85.2, 27.6, 85.5, 27.8)
    print("\ndiscovery queries:")
    print("  keyword 'roads'                 :", search(RECORDS, keyword="roads"))
    print("  bbox over Kathmandu             :", search(RECORDS, bbox=ktm_box))
    print("  bbox over Kathmandu, since 2023 :", search(RECORDS, bbox=ktm_box, after=date(2023, 1, 1)))
    print("  keyword 'elevation'             :", search(RECORDS, keyword="elevation"))
