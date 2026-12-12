# Course: CSC382 Automation and Robotics
# Unit 6: Case studies - Multiple robots: task allocation and collision-free paths
# Assigns pick tasks to three mobile robots with a greedy auction (lowest
# bid = travel distance wins), then moves them on a shared grid with a
# reservation table so no two robots occupy the same cell at the same time.
# Run: python3 robot_multi_robot_coordination.py

from collections import deque

W, H = 10, 6
ROBOTS = {"R1": (0, 0), "R2": (9, 0), "R3": (0, 5)}
TASKS = {"T1": (8, 5), "T2": (2, 1), "T3": (5, 3), "T4": (9, 3), "T5": (1, 4)}


def manhattan(a, b):
    return abs(a[0] - b[0]) + abs(a[1] - b[1])


def auction(robots, tasks):
    pos, load, plan = dict(robots), {r: 0 for r in robots}, {r: [] for r in robots}
    remaining = dict(tasks)
    while remaining:
        bids = [(load[r] + manhattan(pos[r], t), r, name)
                for r in robots for name, t in remaining.items()]
        cost, r, name = min(bids)
        print(f"  {name} at {remaining[name]} -> {r} (bid {cost})")
        load[r] = cost
        pos[r] = remaining.pop(name)
        plan[r].append(pos[r])
    return plan, load


def timed_bfs(start, goal, reserved, t0):
    """Shortest path in (cell, time) space avoiding reserved (cell, t)."""
    q, prev = deque([(start, t0)]), {(start, t0): None}
    while q:
        cell, t = q.popleft()
        if cell == goal:
            path, node = [], (cell, t)
            while node:
                path.append(node)
                node = prev[node]
            return path[::-1]
        x, y = cell
        for nx, ny in ((x, y), (x+1, y), (x-1, y), (x, y+1), (x, y-1)):  # wait or move
            nxt = ((nx, ny), t + 1)
            if (0 <= nx < W and 0 <= ny < H and nxt not in prev
                    and nxt not in reserved and t < t0 + 60):
                prev[nxt] = (cell, t)
                q.append(nxt)
    return None


if __name__ == "__main__":
    print("Task allocation by auction:")
    plan, load = auction(ROBOTS, TASKS)
    reserved, finish = set(), {}
    for r in sorted(plan):                      # priority planning: R1, R2, R3
        cur, t, waits = ROBOTS[r], 0, 0
        for goal in plan[r]:
            path = timed_bfs(cur, goal, reserved, t)
            waits += sum(1 for a, b in zip(path, path[1:]) if a[0] == b[0])
            for cell, tt in path:
                reserved.add((cell, tt))
            cur, t = goal, path[-1][1]
        for extra in range(t + 1, 80):
            reserved.add((cur, extra))          # robot parks at its last cell
        finish[r] = (t, waits)
    print("\nSchedule with reservation table (no collisions):")
    for r in sorted(plan):
        print(f"  {r}: tasks {plan[r]}, finishes at t={finish[r][0]}, waits {finish[r][1]}")
    print(f"Makespan: {max(f[0] for f in finish.values())} time steps")
