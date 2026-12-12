# Course: CSC382 Automation and Robotics
# Unit 4: Path planning - Breadth-first search on an occupancy grid
# The workspace is a grid of free (.) and blocked (#) cells. BFS explores
# outward from the start and finds a shortest path in number of moves
# (4-connected); the path is drawn with '*'.
# Run: python3 robot_grid_path_bfs.py

from collections import deque

GRID = """\
S....#..........
.##..#..#####...
..#..#......#...
..#.....###.#...
..####..#...#.##
........#.#.....
.######.#.#####.
......#...#....G"""


def parse(text):
    g = [list(r) for r in text.splitlines()]
    find = lambda ch: next((r, c) for r, row in enumerate(g)
                           for c, v in enumerate(row) if v == ch)
    return g, find("S"), find("G")


def bfs(g, start, goal):
    prev, q = {start: None}, deque([start])
    while q:
        cur = q.popleft()
        if cur == goal:
            break
        r, c = cur
        for nr, nc in ((r - 1, c), (r + 1, c), (r, c - 1), (r, c + 1)):
            if (0 <= nr < len(g) and 0 <= nc < len(g[0]) and g[nr][nc] != "#"
                    and (nr, nc) not in prev):
                prev[(nr, nc)] = cur
                q.append((nr, nc))
    if goal not in prev:
        return None, len(prev)
    path, node = [], goal
    while node:
        path.append(node)
        node = prev[node]
    return path[::-1], len(prev)


if __name__ == "__main__":
    g, s, goal = parse(GRID)
    path, explored = bfs(g, s, goal)
    print(f"Start {s}, goal {goal}")
    if path is None:
        print("No path")
    else:
        for r, c in path[1:-1]:
            g[r][c] = "*"
        print("\n".join("  " + "".join(row) for row in g))
        print(f"Path length: {len(path) - 1} moves, cells explored: {explored}")
