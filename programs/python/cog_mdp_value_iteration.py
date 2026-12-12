# Course: CSC385 Cognitive Science
# Unit 5: Intelligent agents - sequential decision making under uncertainty
# Solves the classic 4x3 grid-world Markov decision process (Russell &
# Norvig) by value iteration and then by policy iteration: actions succeed
# with probability 0.8 and slip sideways with 0.1 each; living reward -0.04.
# Prints utilities and the optimal policy (should match the textbook).
# Run: python3 cog_mdp_value_iteration.py

ROWS, COLS = 3, 4
WALL, TERMINAL = {(1, 1)}, {(0, 3): 1.0, (1, 3): -1.0}
R_LIVE, GAMMA = -0.04, 1.0
ACTIONS = {"^": (-1, 0), "v": (1, 0), "<": (0, -1), ">": (0, 1)}
SIDE = {"^": "<>", "v": "<>", "<": "^v", ">": "^v"}
STATES = [(r, c) for r in range(ROWS) for c in range(COLS) if (r, c) not in WALL]


def move(s, a):
    r, c = s[0] + ACTIONS[a][0], s[1] + ACTIONS[a][1]
    return (r, c) if 0 <= r < ROWS and 0 <= c < COLS and (r, c) not in WALL else s


def transitions(s, a):
    return [(0.8, move(s, a))] + [(0.1, move(s, b)) for b in SIDE[a]]


def q_value(U, s, a):
    return sum(p * U[s2] for p, s2 in transitions(s, a))


def value_iteration(eps=1e-6):
    U = {s: 0.0 for s in STATES}
    it = 0
    while True:
        it += 1
        new, delta = {}, 0.0
        for s in STATES:
            if s in TERMINAL:
                new[s] = TERMINAL[s]
            else:
                new[s] = R_LIVE + GAMMA * max(q_value(U, s, a) for a in ACTIONS)
            delta = max(delta, abs(new[s] - U[s]))
        U = new
        if delta < eps:
            return U, it


def policy_iteration():
    pi = {s: "^" for s in STATES if s not in TERMINAL}
    U = {s: 0.0 for s in STATES}
    for it in range(1, 100):
        for _ in range(50):                               # approximate policy evaluation
            U = {s: TERMINAL[s] if s in TERMINAL else R_LIVE + GAMMA * q_value(U, s, pi[s])
                 for s in STATES}
        changed = False
        for s in pi:
            best = max(ACTIONS, key=lambda a: q_value(U, s, a))
            if q_value(U, s, best) > q_value(U, s, pi[s]) + 1e-12:
                pi[s], changed = best, True
        if not changed:
            return pi, U, it


def show(U, pi):
    for r in range(ROWS):
        vals, acts = [], []
        for c in range(COLS):
            s = (r, c)
            if s in WALL:
                vals.append("  ####"), acts.append("#")
            else:
                vals.append(f"{U[s]:6.3f}")
                acts.append("+1" if TERMINAL.get(s) == 1 else "-1" if s in TERMINAL else pi[s])
        print("  " + " ".join(vals) + "     " + " ".join(f"{a:>2}" for a in acts))


if __name__ == "__main__":
    U, its = value_iteration()
    pi = {s: max(ACTIONS, key=lambda a: q_value(U, s, a)) for s in STATES if s not in TERMINAL}
    print(f"Value iteration converged in {its} iterations. Utilities and policy:")
    show(U, pi)
    print("(textbook: start state (bottom-left) utility 0.705)\n")
    pi2, U2, its2 = policy_iteration()
    print(f"Policy iteration converged in {its2} improvement steps:")
    show(U2, pi2)
    print("same policy:", pi == pi2)
