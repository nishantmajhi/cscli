# Course: CSC482 Geographical Information System
# Unit 3: Vector and raster data models; GIS data conversion
# Rasterizes vector features onto a grid (polygon by scanline fill with the
# cell-centre rule, line by Bresenham, point by cell lookup), shows the
# area error caused by cell size, then vectorizes a raster region back
# into boundary edges and run-length encodes the raster (compact storage).
# Run: python3 gis_vector_raster_conversion.py

POLY = [(2.0, 1.0), (14.5, 2.5), (16.0, 9.0), (8.0, 11.5), (1.0, 7.0)]   # metres
ROAD = ((0, 11), (19, 0))
WELL = (17.3, 10.6)


def poly_area(p):
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(p, p[1:] + p[:1]))) / 2


def rasterize_polygon(poly, w, h, cell):
    grid = [[0] * w for _ in range(h)]
    for r in range(h):
        yc = (r + 0.5) * cell                              # scanline through cell centres
        xs = []
        for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
            if (y1 > yc) != (y2 > yc):
                xs.append(x1 + (yc - y1) * (x2 - x1) / (y2 - y1))
        xs.sort()
        for a, b in zip(xs[::2], xs[1::2]):
            for c in range(w):
                if a <= (c + 0.5) * cell < b:
                    grid[r][c] = 1
    return grid


def bresenham(x0, y0, x1, y1):
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    err, cells = dx + dy, []
    while True:
        cells.append((x0, y0))
        if (x0, y0) == (x1, y1):
            return cells
        e2 = 2 * err
        if e2 >= dy:
            err, x0 = err + dy, x0 + sx
        if e2 <= dx:
            err, y0 = err + dx, y0 + sy


def rle(row):
    out, prev, n = [], row[0], 0
    for v in row:
        if v == prev:
            n += 1
        else:
            out.append((prev, n))
            prev, n = v, 1
    return out + [(prev, n)]


def boundary_edges(grid):
    """Cell edges between a 1-cell and a 0-cell (or the outside) = polygon outline."""
    h, w = len(grid), len(grid[0])
    edges = 0
    for r in range(h):
        for c in range(w):
            if grid[r][c] == 1:
                for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    rr, cc = r + dr, c + dc
                    if not (0 <= rr < h and 0 <= cc < w) or grid[rr][cc] != 1:
                        edges += 1
    return edges


if __name__ == "__main__":
    print(f"vector polygon area: {poly_area(POLY):.2f} m^2")
    for cell in (4.0, 2.0, 1.0, 0.5):
        w, h = int(20 / cell), int(12 / cell)
        g = rasterize_polygon(POLY, w, h, cell)
        cells = sum(map(sum, g))
        print(f"  cell {cell:3.1f} m: {cells:4d} cells -> {cells * cell * cell:7.2f} m^2")
    cell, w, h = 1.0, 20, 12
    grid = rasterize_polygon(POLY, w, h, cell)
    for x, y in bresenham(*ROAD[0], *ROAD[1]):
        if 0 <= y < h:
            grid[y][x] = 2 if grid[y][x] == 0 else 3
    grid[int(WELL[1])][int(WELL[0])] = 4
    print("\nraster (1 m cells, north up): 1 parcel, 2 road, 3 road in parcel, 4 well")
    for row in reversed(grid):
        print("  " + "".join(".#=X*"[v] for v in row))
    parcel = [[1 if v in (1, 3) else 0 for v in row] for row in grid]
    print(f"\nraster -> vector: parcel outline has {boundary_edges(parcel)} cell edges "
          f"(= perimeter {boundary_edges(parcel) * cell:.0f} m, staircase effect)")
    raw = w * h
    runs = sum(len(rle(row)) for row in grid)
    print(f"run-length encoding: {raw} cells stored as {runs} (value, run) pairs")
    print("row 5 RLE:", rle(grid[5]))
