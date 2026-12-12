# Course: CSC385 Cognitive Science
# Unit 5/8: Decision making - the exploration-exploitation dilemma
# A 4-armed bandit (e.g. choosing among food patches with unknown payoff)
# played by greedy, epsilon-greedy, softmax (Boltzmann) and UCB1 learners,
# averaged over many simulated "participants": prints average reward and
# the percentage of optimal choices over time.
# Run: python3 cog_bandit_exploration.py

import math
import random

ARMS = [0.2, 0.45, 0.5, 0.7]            # reward probabilities (unknown to the agent)
TRIALS, RUNS = 500, 300


def choose(strategy, Q, N, t, rng):
    if strategy == "greedy":
        return max(range(len(Q)), key=lambda a: (Q[a], -a))
    if strategy == "eps-greedy 0.1":
        if rng.random() < 0.1:
            return rng.randrange(len(Q))
        return max(range(len(Q)), key=lambda a: Q[a])
    if strategy == "softmax tau=0.1":
        w = [math.exp(q / 0.1) for q in Q]
        return rng.choices(range(len(Q)), w)[0]
    # UCB1: optimism in the face of uncertainty
    for a in range(len(Q)):
        if N[a] == 0:
            return a
    return max(range(len(Q)), key=lambda a: Q[a] + math.sqrt(2 * math.log(t) / N[a]))


def run(strategy, seed):
    rng = random.Random(seed)
    Q, N = [0.0] * len(ARMS), [0] * len(ARMS)
    rewards, optimal = [], []
    best = ARMS.index(max(ARMS))
    for t in range(1, TRIALS + 1):
        a = choose(strategy, Q, N, t, rng)
        r = 1.0 if rng.random() < ARMS[a] else 0.0
        N[a] += 1
        Q[a] += (r - Q[a]) / N[a]                 # incremental sample mean
        rewards.append(r)
        optimal.append(a == best)
    return rewards, optimal


if __name__ == "__main__":
    strategies = ["greedy", "eps-greedy 0.1", "softmax tau=0.1", "UCB1"]
    print(f"{RUNS} simulated participants x {TRIALS} trials, arms p = {ARMS}\n")
    print(f"{'strategy':16} {'avg reward':>10} {'% optimal t1-50':>16} {'t451-500':>9} {'regret':>7}")
    for s in strategies:
        tot = 0.0
        early = late = 0
        for k in range(RUNS):
            r, o = run(s, k)
            tot += sum(r)
            early += sum(o[:50])
            late += sum(o[-50:])
        avg = tot / (RUNS * TRIALS)
        regret = (max(ARMS) - avg) * TRIALS
        print(f"{s:16} {avg:10.3f} {100 * early / (50 * RUNS):15.1f}% "
              f"{100 * late / (50 * RUNS):8.1f}% {regret:7.1f}")
    print("\nPure greedy locks onto an early lucky arm; some exploration finds the best one.")
