# Course: CSC482 Geographical Information System
# Unit 2/7: Map projections and web-based GIS - Web Mercator (EPSG:3857)
# Projects WGS84 lat/lon to Web Mercator metres and back, computes slippy
# map tile numbers (z/x/y) and pixel positions used by OpenStreetMap-style
# web maps, the ground resolution per pixel at each zoom, and shows the
# scale distortion of Mercator with latitude.
# Run: python3 gis_web_mercator_tiles.py

import math

R = 6378137.0
ORIGIN = math.pi * R                       # 20037508.34 m


def to_mercator(lat, lon):
    x = R * math.radians(lon)
    y = R * math.log(math.tan(math.pi / 4 + math.radians(lat) / 2))
    return x, y


def from_mercator(x, y):
    lon = math.degrees(x / R)
    lat = math.degrees(2 * math.atan(math.exp(y / R)) - math.pi / 2)
    return lat, lon


def tile(lat, lon, z):
    n = 2 ** z
    xt = (lon + 180) / 360 * n
    yt = (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n
    return int(xt), int(yt), int((xt % 1) * 256), int((yt % 1) * 256)


def tile_bounds(x, y, z):
    n = 2 ** z
    lon1, lon2 = x / n * 360 - 180, (x + 1) / n * 360 - 180
    lat1 = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * y / n))))
    lat2 = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * (y + 1) / n))))
    return lat2, lon1, lat1, lon2


if __name__ == "__main__":
    ktm = (27.7172, 85.3240)
    x, y = to_mercator(*ktm)
    print(f"Kathmandu {ktm} -> EPSG:3857 ({x:.2f}, {y:.2f}) m")
    print(f"inverse -> ({from_mercator(x, y)[0]:.6f}, {from_mercator(x, y)[1]:.6f})")
    print(f"world extent: +-{ORIGIN:.2f} m; latitude limit "
          f"{from_mercator(0, ORIGIN)[0]:.6f} deg\n")
    print(f"{'zoom':>4} {'tile x/y':>14} {'pixel':>10} {'m/pixel at KTM':>15}  tile URL")
    for z in (0, 5, 10, 15, 18):
        tx, ty, px, py = tile(*ktm, z)
        res = 2 * ORIGIN / (256 * 2 ** z) * math.cos(math.radians(ktm[0]))
        print(f"{z:4d} {f'{tx}/{ty}':>14} {f'({px},{py})':>10} {res:15.3f}  "
              f"https://tile.openstreetmap.org/{z}/{tx}/{ty}.png")
    print("tile 12 bounds (S, W, N, E):", tuple(round(v, 5) for v in tile_bounds(*tile(*ktm, 12)[:2], 12)))
    print("\nMercator scale factor k = 1/cos(lat) (areas grow by k^2):")
    for lat in (0, 27.7, 45, 60, 75, 85):
        k = 1 / math.cos(math.radians(lat))
        print(f"  lat {lat:5.1f}: k = {k:6.3f}, area exaggeration {k * k:7.2f}x")
