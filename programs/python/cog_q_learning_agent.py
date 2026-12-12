# Course: CSC385 Cognitive Science
# Unit 5: Architecture for intelligent agents - a learning agent
# A Q-learning agent learns, by trial and error and reward only, to reach a
# goal in a small grid world while avoiding a "pit": no model of the world
# is given. Prints the learning curve, the learned greedy policy and values.
# Run: python3 cog_q_learning_agent.py

import random

GRID = ["....G",
        ".#.#P",
        ".....",
        "S#..."]
ROWS, COLS = len(GRID), len(GRID[0])
ACTIONS = {"^": (-1, 0), "v": (1, 0), "<": (0, -1), ">": (0, 1)}


def step(state, action, rng, slip=0.1):
    if rng.random() < slip:                          # stochastic world
        action = rng.choice(list(ACTIONS))
    dr, dc = ACTIONS[action]
    r, c = state[0] + dr, state[1] + dc
    if not (0 <= r < ROWS and 0 <= c < COLS) or GRID[r][c] == "#":
        r, c = state
    cell = GRID[r][c]
    if cell == "G":
        return (r, c), 10.0, True
    if cell == "P":
        return (r, c), -10.0, True
    return (r, c), -0.1, False                       # small cost per step


def train(episodes=800, alpha=0.2, gamma=0.95, seed=1):
    rng = random.Random(seed)
    Q = {}
    start = next((r, c) for r in range(ROWS) for c in range(COLS) if GRID[r][c] == "S")
    curve = []
    for ep in range(episodes):
        eps = max(0.05, 1.0 - ep / 400)               # explore less over time
        s, total, done, n = start, 0.0, False, 0
        while not done and n < 100:
            if rng.random() < eps:
                a = rng.choice(list(ACTIONS))
            else:
                a = max(ACTIONS, key=lambda x: Q.get((s, x), 0.0))
            s2, r, done = step(s, a, rng)
            best_next = 0.0 if done else max(Q.get((s2, x), 0.0) for x in ACTIONS)
            q = Q.get((s, a), 0.0)
            Q[(s, a)] = q + alpha * (r + gamma * best_next - q)   # TD update
            s, total, n = s2, total + r, n + 1
        curve.append(total)
    return Q, curve


if __name__ == "__main__":
    Q, curve = train()
    print("average return per block of 100 episodes:")
    for k in range(0, len(curve), 100):
        block = curve[k:k + 100]
        print(f"  episodes {k:3d}-{k + 99:3d}: {sum(block) / len(block):6.2f}")
    print("\nlearned policy (greedy action per cell):")
    for r in range(ROWS):
        row = ""
        for c in range(COLS):
            if GRID[r][c] in "#GP":
                row += GRID[r][c]
            else:
                row += max(ACTIONS, key=lambda a: Q.get(((r, c), a), 0.0))
        print("   " + row)
    print("\nstate values max_a Q(s,a):")
    for r in range(ROWS):
        print("   " + " ".join(f"{max(Q.get(((r, c), a), 0.0) for a in ACTIONS):6.2f}"
                               if GRID[r][c] not in "#GP" else f"{GRID[r][c]:>6}"
                               for c in range(COLS)))
