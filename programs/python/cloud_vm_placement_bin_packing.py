# Course: CSC481 Introduction to Cloud Computing
# Unit 3: Infrastructure requirements for virtualization - VM placement
# Places VM requests (vCPU, RAM) on physical hosts with first fit, best fit,
# worst fit and first-fit decreasing heuristics (a 2-D bin-packing
# problem), reporting hosts used, per-host utilization and the energy
# saved by consolidation (idle hosts switched off).
# Run: python3 cloud_vm_placement_bin_packing.py

import random

HOST_CPU, HOST_RAM = 16, 64                     # vCPU, GB per physical host
P_IDLE, P_MAX = 100, 250                        # watts per host (linear power model)


def vms(seed=0, n=30):
    rng = random.Random(seed)
    sizes = [(1, 2), (2, 4), (2, 16), (4, 8), (4, 24), (6, 12), (8, 16), (8, 40), (12, 16)]
    return [(f"vm{i:02d}", *rng.choice(sizes)) for i in range(n)]


def fits(host, cpu, ram):
    return host["cpu"] + cpu <= HOST_CPU and host["ram"] + ram <= HOST_RAM


def place(requests, strategy):
    hosts = []
    if strategy == "first fit decreasing":
        requests = sorted(requests, key=lambda v: -(v[1] / HOST_CPU + v[2] / HOST_RAM))
    for name, cpu, ram in requests:
        cands = [h for h in hosts if fits(h, cpu, ram)]
        if not cands:
            hosts.append({"cpu": 0, "ram": 0, "vms": []})
            cands = [hosts[-1]]
        if strategy == "best fit":       # least remaining capacity after placement
            h = min(cands, key=lambda h: (HOST_CPU - h["cpu"] - cpu) / HOST_CPU
                    + (HOST_RAM - h["ram"] - ram) / HOST_RAM)
        elif strategy == "worst fit":    # spread load (most remaining capacity)
            h = max(cands, key=lambda h: (HOST_CPU - h["cpu"]) / HOST_CPU
                    + (HOST_RAM - h["ram"]) / HOST_RAM)
        else:
            h = cands[0]
        h["cpu"] += cpu
        h["ram"] += ram
        h["vms"].append(name)
    return hosts


def power(hosts):
    return sum(P_IDLE + (P_MAX - P_IDLE) * h["cpu"] / HOST_CPU for h in hosts)


if __name__ == "__main__":
    req = vms()
    cpu = sum(v[1] for v in req)
    ram = sum(v[2] for v in req)
    lower = max(-(-cpu // HOST_CPU), -(-ram // HOST_RAM))
    print(f"{len(req)} VMs need {cpu} vCPU and {ram} GB; host = {HOST_CPU} vCPU / {HOST_RAM} GB; "
          f"lower bound {lower} hosts\n")
    for s in ("first fit", "best fit", "worst fit", "first fit decreasing"):
        hosts = place(req, s)
        utils = " ".join(f"{100 * h['cpu'] // HOST_CPU:3d}%" for h in hosts)
        print(f"{s:21} hosts={len(hosts):2d}  power={power(hosts):6.0f} W  CPU util: {utils}")
    best = place(req, "first fit decreasing")
    print("\nFFD placement:")
    for i, h in enumerate(best):
        print(f"  host{i}: cpu {h['cpu']:2d}/{HOST_CPU} ram {h['ram']:2d}/{HOST_RAM}  {', '.join(h['vms'])}")
