# Course: CSC382 Automation and Robotics
# Unit 4: Path planning - A* search on an occupancy grid
# f(n) = g(n) + h(n): cost so far plus an admissible heuristic. Uses
# 8-connected moves (diagonal cost sqrt 2) with the octile distance, and
# compares node expansions with Dijkstra (h = 0).
# Run: python3 robot_astar_path_planning.py

import heapq
import math

GRID = """\
S....#..........
.##..#..#####...
..#..#......#...
..#.....###.#...
..####..#...#.##
........#.#.....
.######.#.#####.
......#...#....G"""

MOVES = [(dr, dc) for dr in (-1, 0, 1) for dc in (-1, 0, 1) if dr or dc]


def octile(a, b):
    dr, dc = abs(a[0] - b[0]), abs(a[1] - b[1])
    return max(dr, dc) + (math.sqrt(2) - 1) * min(dr, dc)


def astar(g, start, goal, h):
    open_heap = [(h(start, goal), 0.0, start)]
    came, cost, expanded = {start: None}, {start: 0.0}, 0
    while open_heap:
        _, gc, cur = heapq.heappop(open_heap)
        if gc > cost[cur]:
            continue                         # stale entry
        expanded += 1
        if cur == goal:
            break
        for dr, dc in MOVES:
            nr, nc = cur[0] + dr, cur[1] + dc
            if not (0 <= nr < len(g) and 0 <= nc < len(g[0])) or g[nr][nc] == "#":
                continue
            if dr and dc and (g[cur[0]][nc] == "#" or g[nr][cur[1]] == "#"):
                continue                     # no corner cutting
            ng = gc + (math.sqrt(2) if dr and dc else 1.0)
            if ng < cost.get((nr, nc), float("inf")):
                cost[(nr, nc)], came[(nr, nc)] = ng, cur
                heapq.heappush(open_heap, (ng + h((nr, nc), goal), ng, (nr, nc)))
    path, n = [], goal
    while n:
        path.append(n)
        n = came[n]
    return path[::-1], cost[goal], expanded


if __name__ == "__main__":
    g = [list(r) for r in GRID.splitlines()]
    s, goal = (0, 0), (7, 15)
    path, c, ex = astar(g, s, goal, octile)
    _, c0, ex0 = astar(g, s, goal, lambda a, b: 0.0)
    for r, col in path[1:-1]:
        g[r][col] = "*"
    print("\n".join("  " + "".join(row) for row in g))
    print(f"A*       : cost {c:.3f}, {len(path)-1} moves, nodes expanded {ex}")
    print(f"Dijkstra : cost {c0:.3f}, nodes expanded {ex0}")
    print("Same optimal cost; the heuristic focuses the search toward the goal.")
