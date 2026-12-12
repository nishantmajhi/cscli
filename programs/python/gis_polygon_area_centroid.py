# Course: CSC482 Geographical Information System
# Unit 3/5: Vector data model and geo-processing - polygon measurements
# Computes area (shoelace formula), perimeter, centroid and orientation of
# polygons in projected coordinates, handles a hole, and computes the area
# of a lat/lon polygon on the sphere (spherical excess approximation used
# by GIS tools) versus a naive planar area in degrees.
# Run: python3 gis_polygon_area_centroid.py

import math

R = 6371008.8


def signed_area(poly):
    return sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1])) / 2


def perimeter(poly):
    return sum(math.dist(a, b) for a, b in zip(poly, poly[1:] + poly[:1]))


def centroid(poly):
    a = signed_area(poly)
    cx = sum((x1 + x2) * (x1 * y2 - x2 * y1) for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]))
    cy = sum((y1 + y2) * (x1 * y2 - x2 * y1) for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]))
    return cx / (6 * a), cy / (6 * a)


def geodesic_area(lonlat):
    """Area on a sphere (m^2): sum of (lon2-lon1)(2 + sin lat1 + sin lat2) * R^2 / 2."""
    total = 0.0
    for (lo1, la1), (lo2, la2) in zip(lonlat, lonlat[1:] + lonlat[:1]):
        total += math.radians(lo2 - lo1) * (2 + math.sin(math.radians(la1)) + math.sin(math.radians(la2)))
    return abs(total * R * R / 2)


if __name__ == "__main__":
    parcel = [(0, 0), (40, 0), (40, 30), (20, 45), (0, 30)]          # metres, anticlockwise
    a = signed_area(parcel)
    print("land parcel:", parcel)
    print(f"  signed area {a:.1f} m^2 ({'anticlockwise' if a > 0 else 'clockwise'}), "
          f"perimeter {perimeter(parcel):.2f} m")
    print(f"  centroid ({centroid(parcel)[0]:.3f}, {centroid(parcel)[1]:.3f})")
    print(f"  = {abs(a) / 10000:.4f} ha = {abs(a) / 508.72:.2f} aana (1 aana = 508.72 m^2)")

    pond = [(10, 10), (15, 10), (15, 20), (10, 20)]
    net = abs(signed_area(parcel)) - abs(signed_area(pond))
    print(f"\nparcel minus a pond hole of {abs(signed_area(pond)):.0f} m^2: {net:.0f} m^2")
    print("clockwise copy has area", signed_area(parcel[::-1]), "(sign shows orientation)")

    # A 1 degree x 1 degree cell near Kathmandu, and a rough outline of Nepal
    cell = [(85, 27), (86, 27), (86, 28), (85, 28)]
    print(f"\n1x1 degree cell at 27-28N: {geodesic_area(cell) / 1e6:,.0f} km^2 "
          f"(at the equator: {geodesic_area([(0, 0), (1, 0), (1, 1), (0, 1)]) / 1e6:,.0f} km^2)")
    nepal = [(80.06, 28.84), (81.3, 30.2), (83.3, 29.4), (85.1, 28.6), (86.0, 27.9),
             (88.2, 27.9), (88.0, 26.4), (85.4, 26.6), (83.4, 27.4), (81.1, 28.3)]
    print(f"rough Nepal outline: {geodesic_area(nepal) / 1e6:,.0f} km^2 (official 147,516 km^2); "
          f"planar 'degree area' {abs(signed_area(nepal)):.2f} deg^2 is meaningless as an area")
