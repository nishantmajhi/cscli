# Course: CSC382 Automation and Robotics
# Unit 3/4: Robot motion control - Obstacle avoidance with a state machine
# A mobile robot on a grid uses a front bump/range sensor and a simple
# finite state machine: FORWARD -> TURN_LEFT on obstacle -> FOLLOW_WALL
# (right-hand rule) -> back to heading for the goal when the way is clear.
# Run: python3 robot_obstacle_avoidance_fsm.py

WORLD = """\
####################
#..................#
#.......####.......#
#.......#..#.......#
#.S.....#..#.....G.#
#.......#..#.......#
#.......####.......#
#..................#
####################"""

DIRS = [(0, 1), (1, 0), (0, -1), (-1, 0)]       # E, S, W, N (row, col)
NAMES = "ESWN"


def run(max_steps=100):
    g = [list(r) for r in WORLD.splitlines()]
    pos = next((r, c) for r, row in enumerate(g) for c, v in enumerate(row) if v == "S")
    goal = next((r, c) for r, row in enumerate(g) for c, v in enumerate(row) if v == "G")
    free = lambda p: g[p[0]][p[1]] != "#"
    ahead = lambda p, d: (p[0] + DIRS[d][0], p[1] + DIRS[d][1])
    heading, state, log = 0, "FORWARD", []
    for step in range(max_steps):
        if pos == goal:
            log.append(f"step {step:2}: GOAL reached at {pos}")
            break
        goal_dir = 0 if goal[1] > pos[1] else 2
        if pos[0] != goal[0] and state == "FORWARD":
            goal_dir = 1 if goal[0] > pos[0] else 3
        old = state
        if state == "FORWARD":
            heading = goal_dir
            if free(ahead(pos, heading)):
                pos = ahead(pos, heading)
            else:
                state = "TURN_LEFT"
        elif state == "TURN_LEFT":
            heading = (heading + 3) % 4
            state = "FOLLOW_WALL"
        elif state == "FOLLOW_WALL":
            right = (heading + 1) % 4
            if free(ahead(pos, right)):            # wall ended: turn right
                heading = right
            elif not free(ahead(pos, heading)):
                heading = (heading + 3) % 4
                continue
            pos = ahead(pos, heading)
            if free(ahead(pos, goal_dir)) and heading != (goal_dir + 2) % 4 \
                    and (pos[0] == goal[0] or goal_dir in (1, 3)):
                state = "FORWARD"
        g[pos[0]][pos[1]] = "*" if g[pos[0]][pos[1]] == "." else g[pos[0]][pos[1]]
        if old != state:
            log.append(f"step {step:2}: {old:11} -> {state:11} at {pos} heading {NAMES[heading]}")
    return g, log


if __name__ == "__main__":
    g, log = run()
    print("State transitions:")
    print("\n".join("  " + l for l in log))
    print("\nPath taken (*):")
    print("\n".join("  " + "".join(r) for r in g))
