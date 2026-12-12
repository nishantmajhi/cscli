# Course: CSC482 Geographical Information System
# Unit 2: Map scales, resolution and representation
# Converts between representative fraction, verbal and graphic scales,
# ground distance and map distance; derives the smallest detectable feature
# (0.5 mm on the map rule), the raster cell size appropriate for a scale,
# the scale of an aerial photograph from focal length and flying height,
# and prints a graphic scale bar.
# Run: python3 gis_map_scale_resolution.py

import math


def ground_distance_m(map_cm, scale):
    return map_cm / 100 * scale


def map_distance_cm(ground_m, scale):
    return ground_m * 100 / scale


def scale_bar(scale, width_cm=10):
    ground = width_cm / 100 * scale                 # metres represented by the bar
    nice = 10 ** math.floor(math.log10(ground))
    for m in (5, 2, 1):
        if m * nice <= ground:
            step = m * nice
            break
    seg_cm = map_distance_cm(step / 4, scale)
    cells = max(1, round(seg_cm * 4))               # 4 characters per cm
    bar = "|" + "|".join(("=" if i % 2 == 0 else "-") * cells for i in range(4)) + "|"
    unit, div = ("km", 1000) if step >= 1000 else ("m", 1)
    labels = ""
    for i in range(5):                              # label under each tick mark
        labels = labels.ljust(i * (cells + 1)) + f"{step / 4 * i / div:g}"
    return bar, f"{labels} {unit}"


if __name__ == "__main__":
    print(f"{'scale':>10} {'1 cm on map =':>15} {'map cm for 1 km':>16} {'min feature (0.5 mm)':>21} "
          f"{'raster cell':>12}")
    for s in (1000, 5000, 25000, 50000, 250000, 1000000):
        g = ground_distance_m(1, s)
        print(f"{'1:' + str(s):>10} {g:12.0f} m {map_distance_cm(1000, s):16.3f} "
              f"{0.0005 * s:18.1f} m {0.0005 * s / 2:10.1f} m")
    print("(cell size = half the minimum mappable feature, following the Nyquist idea)\n")

    print("Topographic sheet 1:25000: a 4.2 cm road segment is", ground_distance_m(4.2, 25000), "m long")
    print("A 2.5 km trail on a 1:50000 map measures", map_distance_cm(2500, 50000), "cm")
    area_map_cm2 = 6.0
    print(f"A 6 cm^2 lake on 1:25000 covers {area_map_cm2 * (25000 / 100) ** 2 / 1e4:.2f} ha "
          "(areas scale with the square)\n")

    f_mm, height_m, terrain_m = 152.0, 3000.0, 1300.0
    photo_scale = (height_m - terrain_m) / (f_mm / 1000)
    print(f"aerial photo: focal length {f_mm} mm, flying {height_m} m above sea level over "
          f"{terrain_m} m terrain -> scale 1:{photo_scale:,.0f}")
    print(f"23 cm photo covers {0.23 * photo_scale / 1000:.2f} km on a side\n")
    for s in (25000, 50000):
        bar, labels = scale_bar(s)
        print(f"graphic scale for 1:{s}:")
        print("  " + bar)
        print("  " + labels)
