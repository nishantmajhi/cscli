# Course: CSC482 Geographical Information System
# Unit 5: Raster analysis - re-sampling, mosaic and clip
# Rasters carry a geotransform (origin x, y and cell size). The program
# resamples a DEM to a finer and a coarser grid with nearest neighbour and
# bilinear interpolation (and block averaging), mosaics two adjacent tiles
# (mean in the overlap) and clips the mosaic to a bounding box.
# Run: python3 gis_raster_resampling_mosaic.py


class Raster:
    def __init__(self, x0, y0, cell, data, nodata=None):
        self.x0, self.y0, self.cell, self.data, self.nodata = x0, y0, cell, data, nodata

    @property
    def rows(self):
        return len(self.data)

    @property
    def cols(self):
        return len(self.data[0])

    def center(self, r, c):            # row 0 is the north edge (y decreases downward)
        return self.x0 + (c + 0.5) * self.cell, self.y0 - (r + 0.5) * self.cell

    def value_nearest(self, x, y):
        c, r = int((x - self.x0) // self.cell), int((self.y0 - y) // self.cell)
        if 0 <= r < self.rows and 0 <= c < self.cols:
            return self.data[r][c]
        return None

    def value_bilinear(self, x, y):
        fc = (x - self.x0) / self.cell - 0.5
        fr = (self.y0 - y) / self.cell - 0.5
        c0 = max(0, min(self.cols - 2, int(fc // 1)))
        r0 = max(0, min(self.rows - 2, int(fr // 1)))
        tx, ty = min(max(fc - c0, 0), 1), min(max(fr - r0, 0), 1)
        d = self.data
        top = d[r0][c0] * (1 - tx) + d[r0][c0 + 1] * tx
        bot = d[r0 + 1][c0] * (1 - tx) + d[r0 + 1][c0 + 1] * tx
        return top * (1 - ty) + bot * ty

    def show(self, title, fmt="{:7.1f}"):
        print(f"{title}  origin=({self.x0}, {self.y0}) cell={self.cell} size={self.rows}x{self.cols}")
        for row in self.data:
            print("  " + " ".join(fmt.format(v) if v is not None else "   ----" for v in row))


def resample(src, cell, method):
    cols = round(src.cols * src.cell / cell)
    rows = round(src.rows * src.cell / cell)
    out = Raster(src.x0, src.y0, cell, [[0.0] * cols for _ in range(rows)])
    for r in range(rows):
        for c in range(cols):
            x, y = out.center(r, c)
            out.data[r][c] = (src.value_nearest(x, y) if method == "nearest"
                              else src.value_bilinear(x, y))
    return out


def block_average(src, k):
    data = [[sum(src.data[r + i][c + j] for i in range(k) for j in range(k)) / (k * k)
             for c in range(0, src.cols, k)] for r in range(0, src.rows, k)]
    return Raster(src.x0, src.y0, src.cell * k, data)


def mosaic(a, b):
    x0, y0 = min(a.x0, b.x0), max(a.y0, b.y0)
    x1 = max(a.x0 + a.cols * a.cell, b.x0 + b.cols * b.cell)
    y1 = min(a.y0 - a.rows * a.cell, b.y0 - b.rows * b.cell)
    out = Raster(x0, y0, a.cell, [[None] * round((x1 - x0) / a.cell)
                                  for _ in range(round((y0 - y1) / a.cell))])
    for r in range(out.rows):
        for c in range(out.cols):
            vals = [v for v in (a.value_nearest(*out.center(r, c)), b.value_nearest(*out.center(r, c)))
                    if v is not None]
            out.data[r][c] = sum(vals) / len(vals) if vals else None   # mean in overlap
    return out


def clip(src, xmin, ymin, xmax, ymax):
    c0, c1 = int((xmin - src.x0) // src.cell), int((xmax - src.x0) // src.cell)
    r0, r1 = int((src.y0 - ymax) // src.cell), int((src.y0 - ymin) // src.cell)
    return Raster(src.x0 + c0 * src.cell, src.y0 - r0 * src.cell, src.cell,
                  [row[c0:c1] for row in src.data[r0:r1]])


if __name__ == "__main__":
    dem = Raster(500000, 3070000, 30, [[1300 + 10 * r + 5 * c for c in range(4)] for r in range(4)])
    dem.data[1][2] = 1400                                         # a small hill
    dem.show("DEM 30 m")
    resample(dem, 15, "nearest").show("\nnearest neighbour to 15 m (blocky, keeps original values)")
    resample(dem, 15, "bilinear").show("\nbilinear to 15 m (smooth)")
    block_average(dem, 2).show("\nblock average to 60 m (coarser)")
    west = Raster(0, 90, 30, [[1, 2, 3], [4, 5, 6], [7, 8, 9]])
    east = Raster(60, 90, 30, [[13, 14, 15], [16, 17, 18], [19, 20, 21]])
    m = mosaic(west, east)
    m.show("\nmosaic of two tiles overlapping in one column (mean in overlap)")
    clip(m, 30, 0, 120, 60).show("\nclip to x 30-120, y 0-60")
