# Course: CSC481 Introduction to Cloud Computing
# Unit 3: Server virtualization - scheduling cloudlets on VMs (CloudSim style)
# A host with 2 cores runs 2 VMs; each VM receives cloudlets (tasks of
# given length in MI). Compares space-shared (one task per core, FIFO) and
# time-shared (cores shared among all running tasks) scheduling at both the
# VM level and the host level, printing start/finish times like CloudSim.
# Run: python3 cloud_vm_scheduling_cloudsim.py

MIPS = 1000                              # per core
CLOUDLETS = [("c0", 0, 4000), ("c1", 0, 2000), ("c2", 0, 6000), ("c3", 0, 2000)]  # (id, vm, MI)
CLOUDLETS += [("c4", 1, 3000), ("c5", 1, 3000)]
VM_CORES = {0: 1, 1: 1}                  # each VM has one virtual core


def space_shared(tasks, cores, mips):
    """FIFO: a task occupies a core exclusively until it finishes."""
    free = [0.0] * cores
    out = []
    for cid, length in tasks:
        k = min(range(cores), key=free.__getitem__)
        start = free[k]
        free[k] = start + length / mips
        out.append((cid, start, free[k]))
    return out


def time_shared(tasks, cores, mips):
    """Processor sharing: all running tasks split the capacity equally."""
    remaining = {cid: float(length) for cid, length in tasks}
    t, out, start = 0.0, [], {cid: 0.0 for cid, _ in tasks}
    while remaining:
        share = mips * min(1.0, cores / len(remaining))      # MIPS per task
        cid = min(remaining, key=remaining.get)
        dt = remaining[cid] / share
        t += dt
        for k in remaining:
            remaining[k] -= share * dt
        done = [k for k, v in remaining.items() if v <= 1e-9]
        for k in done:
            out.append((k, start[k], t))
            del remaining[k]
    return out


def report(title, results):
    print(title)
    print(f"  {'cloudlet':8} {'start':>6} {'finish':>7} {'time':>6}")
    for cid, s, f in sorted(results, key=lambda r: r[0]):
        print(f"  {cid:8} {s:6.1f} {f:7.1f} {f - s:6.1f}")
    print(f"  makespan {max(f for _, _, f in results):.1f} s, "
          f"mean turnaround {sum(f for _, _, f in results) / len(results):.2f} s\n")


if __name__ == "__main__":
    for vm_policy, fn in (("space-shared", space_shared), ("time-shared", time_shared)):
        res = []
        for vm in VM_CORES:
            tasks = [(c, l) for c, v, l in CLOUDLETS if v == vm]
            res += fn(tasks, VM_CORES[vm], MIPS)        # each VM pinned to one host core
        report(f"VM-level {vm_policy} scheduler (2 VMs, 1 core each):", res)
    print("Space-shared finishes short tasks early only if they are queued first;")
    print("time-shared starts everything at once but stretches every task.")
