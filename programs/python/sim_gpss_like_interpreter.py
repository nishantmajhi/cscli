# Course: CSC328 Simulation and Modeling
# Unit 8: Simulation Languages - GPSS (a tiny GPSS-style interpreter)
# Runs a block-diagram model written in GPSS syntax (GENERATE, QUEUE, SEIZE,
# DEPART, ADVANCE, RELEASE, TERMINATE, START) using a future events chain
# and a current events chain, then prints GPSS-style facility and queue
# reports. Model: the classic one-barber shop.
# Run: python3 sim_gpss_like_interpreter.py

import heapq
import random

MODEL = """
* One-chair barber shop: customers every 18+-6 min, haircut 16+-4 min
        GENERATE  18,6        customers arrive
        QUEUE     LINE        join the waiting line
        SEIZE     BARBER      capture the barber
        DEPART    LINE        leave the line
        ADVANCE   16,4        haircut
        RELEASE   BARBER      free the barber
        TERMINATE 1           leave the shop, count one
        START     100         simulate until 100 customers are done
"""


class Xact:
    count = 0

    def __init__(self, t):
        Xact.count += 1
        self.id, self.block, self.born, self.q_enter = Xact.count, 0, t, {}


class GPSS:
    def __init__(self, text, seed=1):
        self.blocks, self.start = [], None
        for line in text.strip().splitlines():
            if line.startswith("*") or not line.strip():
                continue                                      # comment card
            parts = line.split()
            op, args = parts[0], parts[1].split(",") if len(parts) > 1 else []
            if op == "START":
                self.start = int(args[0])
            else:
                self.blocks.append((op, args))
        self.rng = random.Random(seed)
        self.clock, self.fec, self.cec, self.seq = 0, [], [], 0
        self.fac = {}                                          # name -> stats
        self.que = {}
        self.term_count = 0

    def spread(self, a, b):
        return self.rng.randint(int(a) - int(b), int(a) + int(b))

    def future(self, t, x):
        self.seq += 1
        heapq.heappush(self.fec, (t, self.seq, x))

    def schedule_generate(self):
        op, args = self.blocks[0]
        x = Xact(None)
        self.future(self.clock + self.spread(*args), x)

    def queue_stats(self, name):
        q = self.que.setdefault(name, {"cur": 0, "max": 0, "entries": 0, "zero": 0,
                                       "area": 0.0, "last": 0, "time": 0.0})
        q["area"] += q["cur"] * (self.clock - q["last"])
        q["last"] = self.clock
        return q

    def facility(self, name):
        return self.fac.setdefault(name, {"owner": None, "entries": 0, "busy": 0.0, "since": 0})

    def move(self, x):
        """Move a transaction through blocks until it is delayed or blocked."""
        while True:
            op, args = self.blocks[x.block]
            if op == "GENERATE":
                x.born = self.clock
                self.schedule_generate()                       # next arrival
            elif op == "QUEUE":
                q = self.queue_stats(args[0])
                q["cur"] += 1
                q["entries"] += 1
                q["max"] = max(q["max"], q["cur"])
                x.q_enter[args[0]] = self.clock
            elif op == "SEIZE":
                f = self.facility(args[0])
                if f["owner"] is not None:
                    return "blocked"                           # stays on current chain
                f["owner"], f["since"] = x.id, self.clock
                f["entries"] += 1
            elif op == "DEPART":
                q = self.queue_stats(args[0])
                q["cur"] -= 1
                waited = self.clock - x.q_enter.pop(args[0])
                q["time"] += waited
                q["zero"] += waited == 0
            elif op == "ADVANCE":
                x.block += 1
                self.future(self.clock + self.spread(*args), x)
                return "delayed"
            elif op == "RELEASE":
                f = self.facility(args[0])
                f["busy"] += self.clock - f["since"]
                f["owner"] = None
            elif op == "TERMINATE":
                self.term_count += int(args[0]) if args else 0
                return "gone"
            x.block += 1

    def run(self):
        self.schedule_generate()
        while self.term_count < self.start:
            t, _, x = heapq.heappop(self.fec)
            self.clock = t
            self.cec.append(x)
            while self.fec and self.fec[0][0] == t:            # all events at this time
                self.cec.append(heapq.heappop(self.fec)[2])
            progress = True
            while progress and self.term_count < self.start:   # scan the current chain
                progress = False
                for x in list(self.cec):
                    if self.move(x) != "blocked":              # delayed or terminated
                        self.cec.remove(x)
                        progress = True                        # may have freed a facility
        self.report()

    def report(self):
        print(f"Simulation ended at clock {self.clock} after {self.term_count} terminations\n")
        print("FACILITY  ENTRIES  UTIL.  AVE.TIME")
        for name, f in self.fac.items():
            busy = f["busy"] + (self.clock - f["since"] if f["owner"] else 0)
            print(f"{name:9} {f['entries']:7} {busy / self.clock:6.3f} {busy / f['entries']:9.2f}")
        print("\nQUEUE  MAX  CONT. ENTRY ENTRY(0)  AVE.CONT.  AVE.TIME  AVE.(-0)")
        for name in self.que:
            q = self.queue_stats(name)
            nz = q["entries"] - q["zero"]
            print(f"{name:6} {q['max']:4} {q['cur']:5} {q['entries']:5} {q['zero']:8} "
                  f"{q['area'] / self.clock:10.3f} {q['time'] / q['entries']:9.2f} "
                  f"{(q['time'] / nz if nz else 0):9.2f}")


def main():
    print("GPSS model:")
    print(MODEL)
    GPSS(MODEL, seed=3).run()


if __name__ == "__main__":
    main()
