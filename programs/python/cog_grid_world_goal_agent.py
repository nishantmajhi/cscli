# Course: CSC385 Cognitive Science
# Unit 5: Cognitive system - architecture for intelligent agents
# A goal-based agent in a grid world runs the perceive -> update model ->
# plan -> act cycle. It only senses neighbouring cells, keeps an internal
# map (its beliefs), plans with breadth-first search over what it believes,
# and replans when it discovers a wall that blocks its plan.
# Run: python3 cog_grid_world_goal_agent.py

from collections import deque

WORLD = [
    "S....#....",
    ".##..#.##.",
    "..#....#..",
    "..####.#..",
    "......#..G",
]
ROWS, COLS = len(WORLD), len(WORLD[0])
MOVES = {"N": (-1, 0), "S": (1, 0), "W": (0, -1), "E": (0, 1)}


def find(ch):
    return next((r, c) for r in range(ROWS) for c in range(COLS) if WORLD[r][c] == ch)


class Agent:
    def __init__(self, start, goal):
        self.pos, self.goal = start, goal
        self.belief = {}                     # (r, c) -> '#' or '.'; unknown = free
        self.plan, self.replans = [], 0

    def perceive(self):
        """Sensors: the four neighbouring cells."""
        r, c = self.pos
        for dr, dc in MOVES.values():
            nr, nc = r + dr, c + dc
            if 0 <= nr < ROWS and 0 <= nc < COLS:
                self.belief[(nr, nc)] = WORLD[nr][nc] if WORLD[nr][nc] == "#" else "."

    def free(self, cell):
        r, c = cell
        return 0 <= r < ROWS and 0 <= c < COLS and self.belief.get(cell, ".") != "#"

    def make_plan(self):
        """BFS on the believed map (optimistic about unknown cells)."""
        prev, q = {self.pos: None}, deque([self.pos])
        while q:
            cur = q.popleft()
            if cur == self.goal:
                break
            for name, (dr, dc) in MOVES.items():
                nxt = (cur[0] + dr, cur[1] + dc)
                if nxt not in prev and self.free(nxt):
                    prev[nxt] = (cur, name)
                    q.append(nxt)
        path, cur = [], self.goal
        while prev.get(cur):
            cur, name = prev[cur]
            path.append(name)
        return path[::-1]

    def step(self):
        self.perceive()
        if self.plan:
            dr, dc = MOVES[self.plan[0]]
            if not self.free((self.pos[0] + dr, self.pos[1] + dc)):
                self.plan = []                       # plan invalidated by new percept
        if not self.plan:
            self.plan = self.make_plan()
            self.replans += 1
        action = self.plan.pop(0)
        dr, dc = MOVES[action]
        self.pos = (self.pos[0] + dr, self.pos[1] + dc)
        return action


def show(agent):
    for r in range(ROWS):
        row = ""
        for c in range(COLS):
            if (r, c) == agent.pos:
                row += "A"
            elif (r, c) == agent.goal:
                row += "G"
            else:
                row += agent.belief.get((r, c), "?")
        print("   " + row)


if __name__ == "__main__":
    agent = Agent(find("S"), find("G"))
    actions = []
    while agent.pos != agent.goal and len(actions) < 100:
        actions.append(agent.step())
    print("Actions:", "".join(actions))
    print(f"Reached goal in {len(actions)} moves with {agent.replans} (re)plans.")
    print("Agent's final internal map (? = never sensed, # = known wall):")
    show(agent)
