# Course: CSC328 Simulation and Modeling
# Unit 2: Discrete Event Simulation - representation of time, simulation clock
# Simulates the same single-machine job shop with (1) fixed-increment time
# advance (clock ticks by dt and checks for events) and (2) next-event time
# advance (clock jumps to the earliest event in the future event list).
# Run: python3 sim_time_advance_methods.py

import heapq

# Arrival times and service times of 6 jobs (minutes), fixed for comparison.
ARRIVALS = [0.0, 1.3, 2.1, 6.4, 6.9, 11.2]
SERVICE = [2.0, 1.5, 3.2, 0.8, 2.4, 1.1]


def next_event():
    fel = [(t, "arrival", i) for i, t in enumerate(ARRIVALS)]
    heapq.heapify(fel)                       # future event list ordered by time
    clock, busy, queue, steps, log = 0.0, False, [], 0, []
    while fel:
        clock, kind, job = heapq.heappop(fel)
        steps += 1
        if kind == "arrival":
            if busy:
                queue.append(job)
            else:
                busy = True
                heapq.heappush(fel, (clock + SERVICE[job], "departure", job))
        else:
            log.append((job, clock))
            if queue:
                nxt = queue.pop(0)
                heapq.heappush(fel, (clock + SERVICE[nxt], "departure", nxt))
            else:
                busy = False
        print(f"   clock {clock:5.2f}: {kind:9} job {job}  queue {queue}")
    return log, steps


def fixed_increment(dt):
    clock, busy_until, current, queue, steps, log = 0.0, None, None, [], 0, []
    pending = list(range(len(ARRIVALS)))
    while pending or queue or current is not None:
        steps += 1
        # Events that happened "somewhere in this tick" are all treated as at its end.
        if current is not None and busy_until <= clock + 1e-9:
            log.append((current, clock))
            current = None
        while pending and ARRIVALS[pending[0]] <= clock + 1e-9:
            queue.append(pending.pop(0))
        if current is None and queue:
            current = queue.pop(0)
            busy_until = clock + SERVICE[current]
        clock += dt
    return log, steps


def main():
    print("Next-event time advance:")
    exact, steps = next_event()
    print(f"   {steps} clock updates\n")
    print("Fixed-increment time advance:")
    print(f"{'dt':>6} {'clock steps':>12}   departure times (exact: "
          f"{[round(t, 1) for _, t in exact]})")
    for dt in (1.0, 0.5, 0.1, 0.01):
        log, steps = fixed_increment(dt)
        print(f"{dt:6} {steps:12}   {[round(t, 2) for _, t in log]}")
    print("Large dt distorts event times; small dt costs many empty steps.")
    print("Next-event advance is exact and only touches the clock at events.")


if __name__ == "__main__":
    main()
