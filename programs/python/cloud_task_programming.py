# Course: CSC481 Introduction to Cloud Computing
# Unit 4: Task programming (the Aneka task model) and scientific workflows
# Independent tasks of a parameter sweep are submitted to an executor and
# collected through futures; then a workflow (DAG) of dependent tasks is
# scheduled level by level, as a cloud task scheduler does, and its
# critical path and makespan are reported.
# Run: python3 cloud_task_programming.py

import math
from concurrent.futures import ThreadPoolExecutor, as_completed


def simulate_projectile(angle_deg, v=50.0, g=9.81):
    """One task of a parameter sweep: range of a projectile."""
    a = math.radians(angle_deg)
    return angle_deg, v * v * math.sin(2 * a) / g


WORKFLOW = {                       # task: (duration s, dependencies)
    "fetch_data":   (4, []),
    "clean":        (3, ["fetch_data"]),
    "split":        (1, ["clean"]),
    "train_a":      (8, ["split"]),
    "train_b":      (6, ["split"]),
    "train_c":      (7, ["split"]),
    "evaluate":     (2, ["train_a", "train_b", "train_c"]),
    "make_report":  (1, ["evaluate"]),
    "archive_raw":  (5, ["fetch_data"]),
}


def schedule(dag, workers):
    """List scheduling: run ready tasks on the earliest free worker."""
    finish, free = {}, [0.0] * workers
    done, order = set(), []
    while len(done) < len(dag):
        ready = [t for t in dag if t not in done and all(d in done for d in dag[t][1])]
        # longest task first among ready ones
        for t in sorted(ready, key=lambda t: -dag[t][0]):
            w = min(range(workers), key=free.__getitem__)
            start = max(free[w], max((finish[d] for d in dag[t][1]), default=0))
            finish[t] = start + dag[t][0]
            free[w] = finish[t]
            order.append((start, finish[t], t, w))
            done.add(t)
    return order, max(finish.values())


def critical_path(dag):
    memo = {}

    def longest(t):
        if t not in memo:
            memo[t] = dag[t][0] + max((longest(d) for d in dag[t][1]), default=0)
        return memo[t]
    end = max(dag, key=longest)
    path, t = [end], end
    while dag[t][1]:
        t = max(dag[t][1], key=longest)
        path.append(t)
    return path[::-1], longest(end)


if __name__ == "__main__":
    print("Parameter sweep: 17 independent tasks submitted to a 4-worker executor")
    with ThreadPoolExecutor(4) as ex:
        futures = {ex.submit(simulate_projectile, a): a for a in range(5, 90, 5)}
        results = sorted(f.result() for f in as_completed(futures))
    for angle, rng in results:
        print(f"  angle {angle:2d} deg -> range {rng:7.2f} m")
    best = max(results, key=lambda r: r[1])
    print(f"  best angle: {best[0]} deg (theory 45)\n")

    path, length = critical_path(WORKFLOW)
    print("workflow critical path:", " -> ".join(path), f"({length} s)")
    serial = sum(d for d, _ in WORKFLOW.values())
    for workers in (1, 2, 3, 4):
        order, makespan = schedule(WORKFLOW, workers)
        print(f"  {workers} worker(s): makespan {makespan:4.0f} s, speedup {serial / makespan:.2f}")
    order, _ = schedule(WORKFLOW, 3)
    print("\nschedule on 3 workers (start-end task @worker):")
    for s, f, t, w in sorted(order):
        print(f"  {s:4.0f}-{f:4.0f}  {t:12} @w{w}")
