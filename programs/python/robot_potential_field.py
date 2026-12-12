# Course: CSC382 Automation and Robotics
# Unit 4: Path planning - Artificial potential fields
# The goal attracts the robot (quadratic potential) and obstacles repel it
# within an influence radius. The robot follows the negative gradient;
# a second case shows the classic local-minimum trap.
# Run: python3 robot_potential_field.py

import math

K_ATT, K_REP, RHO0, STEP = 1.0, 0.8, 1.5, 0.05


def force(p, goal, obstacles):
    fx, fy = K_ATT * (goal[0] - p[0]), K_ATT * (goal[1] - p[1])
    for ox, oy, r in obstacles:
        dx, dy = p[0] - ox, p[1] - oy
        d = max(math.hypot(dx, dy) - r, 1e-3)    # distance to obstacle surface
        if d < RHO0:
            mag = K_REP * (1 / d - 1 / RHO0) / d ** 2
            n = math.hypot(dx, dy)
            fx += mag * dx / n
            fy += mag * dy / n
    return fx, fy


def plan(start, goal, obstacles, max_steps=1500):
    p, path = start, [start]
    for _ in range(max_steps):
        if math.hypot(goal[0] - p[0], goal[1] - p[1]) < 0.1:
            return path, "reached goal"
        fx, fy = force(p, goal, obstacles)
        n = math.hypot(fx, fy)
        if n < 1e-3:
            return path, "stuck in local minimum"
        p = (p[0] + STEP * fx / n, p[1] + STEP * fy / n)
        path.append(p)
    return path, "stuck (oscillating in local minimum)"


def draw(path, obstacles, goal, w=21, h=11):
    g = [["." for _ in range(w)] for _ in range(h)]
    for j in range(h):
        for i in range(w):
            if any(math.hypot(i - ox, j - oy) <= r for ox, oy, r in obstacles):
                g[h - 1 - j][i] = "#"
    for x, y in path:
        i, j = round(x), round(y)
        if 0 <= i < w and 0 <= j < h and g[h - 1 - j][i] == ".":
            g[h - 1 - j][i] = "*"
    g[h - 1 - round(goal[1])][round(goal[0])] = "G"
    return "\n".join("  " + "".join(r) for r in g)


if __name__ == "__main__":
    goal = (19.0, 8.0)
    obstacles = [(7.0, 4.0, 1.5), (13.0, 7.0, 1.2), (12.0, 2.0, 1.0)]
    path, status = plan((1.0, 1.0), goal, obstacles)
    print(f"Case 1: {status} in {len(path)-1} steps")
    print(draw(path, obstacles, goal))
    trap = [(10.0, 5.0, 1.0), (10.0, 3.0, 1.0), (10.0, 7.0, 1.0)]
    path, status = plan((2.0, 5.0), (18.0, 5.0), trap)
    end = path[-1]
    print(f"\nCase 2 (wall of obstacles straight ahead): {status}"
          f" near ({end[0]:.2f}, {end[1]:.2f})")
    print(draw(path, trap, (18.0, 5.0)))
