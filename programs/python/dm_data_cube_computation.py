# Course: CSC410 Data Warehousing and Data Mining
# Unit 4: Data cube technology - full cube, iceberg cube, closed cells
# Computes all 2^n cuboids (group-bys) of a 3-dimensional fact table,
# computing each from its smallest already-computed parent (shared
# aggregation), then an iceberg cube (count >= min_sup) and the closed cells.
# Run: python3 dm_data_cube_computation.py

from collections import defaultdict
from itertools import combinations

DIMS = ("city", "item", "year")
ROWS = [("KTM", "phone", 2023), ("KTM", "phone", 2024), ("KTM", "tv", 2023),
        ("PKR", "phone", 2023), ("PKR", "tv", 2024), ("PKR", "tv", 2024),
        ("BRT", "laptop", 2023), ("KTM", "phone", 2023)]
STAR = "*"


def full_cube(rows):
    n = len(DIMS)
    cube = {}
    base = defaultdict(int)
    for r in rows:
        base[r] += 1
    cube[tuple(range(n))] = dict(base)
    for k in range(n - 1, -1, -1):                      # from finer to coarser
        for dims in combinations(range(n), k):
            # parent: smallest computed cuboid with one more dimension
            parents = [dims + (d,) for d in range(n) if d not in dims]
            parent = min((tuple(sorted(p)) for p in parents), key=lambda p: len(cube[p]))
            agg = defaultdict(int)
            for cell, cnt in cube[parent].items():
                key = tuple(cell[parent.index(d)] for d in dims)
                agg[key] += cnt
            cube[dims] = dict(agg)
    return cube


def as_cell(dims, key):
    vals = [STAR] * len(DIMS)
    for d, v in zip(dims, key):
        vals[d] = v
    return tuple(vals)


if __name__ == "__main__":
    cube = full_cube(ROWS)
    total_cells = 0
    for dims in sorted(cube, key=len, reverse=True):
        name = "(" + ", ".join(DIMS[d] for d in dims) + ")" if dims else "() apex"
        cells = cube[dims]
        total_cells += len(cells)
        print(f"Cuboid {name:22} {len(cells):2} cells: " +
              ", ".join(f"{'/'.join(map(str, k)) or 'all'}={v}" for k, v in sorted(cells.items(), key=str)))
    print(f"\nFull cube: {len(cube)} cuboids (2^{len(DIMS)}), {total_cells} cells")
    min_sup = 2
    iceberg = {as_cell(d, k): v for d, cells in cube.items() for k, v in cells.items() if v >= min_sup}
    print(f"Iceberg cube (count >= {min_sup}): {len(iceberg)} cells")
    # A cell is closed if no more specific cell (descendant) has the same count.
    def more_specific(a, b):
        return a != b and all(x == STAR or x == y for x, y in zip(a, b))
    all_cells = {as_cell(d, k): v for d, cells in cube.items() for k, v in cells.items()}
    closed = [c for c, v in all_cells.items()
              if not any(more_specific(c, o) and all_cells[o] == v for o in all_cells)]
    print(f"Closed cells ({len(closed)} of {len(all_cells)}): a closed cube stores only these")
    for c in sorted(closed, key=str):
        print(f"   {c} count={all_cells[c]}")
