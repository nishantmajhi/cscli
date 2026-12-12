# Course: CSC382 Automation and Robotics
# Unit 6: Robot cell design and selection of a robot
# (1) Weighted-score selection among candidate robots for a task.
# (2) Cycle time of a machine-tending robot cell: robot-centred cell with
# two CNC machines; finds the bottleneck and hourly throughput.
# Run: python3 robot_cell_design_selection.py

REQUIREMENTS = {"payload_kg": 8, "reach_mm": 1100, "repeatability_mm": 0.05}
WEIGHTS = {"payload": 0.25, "reach": 0.20, "repeatability": 0.25,
           "speed": 0.15, "cost": 0.15}

CANDIDATES = [
    # name, payload kg, reach mm, repeatability mm, speed deg/s, cost (k$)
    ("Articulated A6", 10, 1400, 0.03, 250, 45),
    ("SCARA S4", 6, 800, 0.01, 600, 25),
    ("Articulated B6", 12, 1200, 0.08, 220, 32),
    ("Gantry G3", 50, 3000, 0.05, 150, 70),
]


def score(c):
    name, pay, reach, rep, speed, cost = c
    if pay < REQUIREMENTS["payload_kg"] or reach < REQUIREMENTS["reach_mm"] \
            or rep > REQUIREMENTS["repeatability_mm"]:
        return None
    # normalise each criterion to 0..1 over the candidates (benefit or cost)
    col = lambda i: [x[i] for x in CANDIDATES]
    norm = lambda v, vals, benefit: ((v - min(vals)) / (max(vals) - min(vals))
                                     if benefit else (max(vals) - v) / (max(vals) - min(vals)))
    return (WEIGHTS["payload"] * norm(pay, col(1), True)
            + WEIGHTS["reach"] * norm(reach, col(2), True)
            + WEIGHTS["repeatability"] * norm(rep, col(3), False)
            + WEIGHTS["speed"] * norm(speed, col(4), True)
            + WEIGHTS["cost"] * norm(cost, col(5), False))


if __name__ == "__main__":
    print("Requirements:", REQUIREMENTS)
    for c in CANDIDATES:
        s = score(c)
        print(f"  {c[0]:16} " + ("rejected (fails a requirement)" if s is None
                                 else f"weighted score {s:.3f}"))
    ok = [c for c in CANDIDATES if score(c) is not None]
    print("Selected robot:", max(ok, key=score)[0])

    print("\nMachine-tending cell: 1 robot serves 2 CNC machines (times in s)")
    robot_tasks = {"pick raw part": 4, "load machine": 6, "unload finished": 6,
                   "place finished": 4, "travel between stations": 3}
    machine_time = 55
    per_part_robot = sum(robot_tasks.values())
    for k, v in robot_tasks.items():
        print(f"   {k:26}{v:4}")
    n = 2
    # Each machine cycles every machining + load/unload; the robot serves n machines.
    machine_cycle = machine_time + robot_tasks["load machine"] + robot_tasks["unload finished"]
    robot_cycle = n * per_part_robot
    cycle = max(machine_cycle, robot_cycle)
    print(f"Robot busy time per cycle ({n} parts): {robot_cycle} s")
    print(f"Machine cycle (machining + load + unload): {machine_cycle} s")
    print(f"Cell cycle = {cycle} s -> bottleneck: {'robot' if robot_cycle > machine_cycle else 'machines'}")
    print(f"Throughput = {n * 3600 / cycle:.1f} parts/hour,"
          f" robot utilisation {robot_cycle / cycle * 100:.0f}%")
    best_n = max(1, machine_cycle // per_part_robot)
    print(f"Max machines one robot can keep busy: {best_n}")
