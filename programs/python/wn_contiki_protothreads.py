# Course: CSC331 Wireless Networking
# Unit 7: Wireless sensor networks and IoT (lab 7: Contiki OS and IoT/WSN)
# Contiki OS runs event-driven "protothreads" on tiny sensor nodes. This
# program imitates that model with Python generators: PROCESS_WAIT_EVENT is
# a yield, etimers post timer events, a sensing process samples a
# temperature sensor, and a radio process sends readings over a lossy link
# with retransmissions - all scheduled by a cooperative event kernel.
# Run: python3 wn_contiki_protothreads.py

import heapq
import random


class Kernel:
    """Cooperative event kernel: processes run until they yield (wait)."""
    def __init__(self):
        self.time, self.queue, self.seq, self.procs = 0.0, [], 0, {}
        self.waiting = {}                              # process -> what it waits for

    def start(self, name, gen):
        self.procs[name] = gen
        self.post(0.0, name, ("INIT", None))

    def post(self, delay, name, event):
        self.seq += 1
        heapq.heappush(self.queue, (self.time + delay, self.seq, name, event))

    def run(self, until):
        while self.queue and self.queue[0][0] <= until:
            self.time, _, name, event = heapq.heappop(self.queue)
            if self.waiting.get(name) == "etimer" and event[0] != "TIMER":
                self.post(0.05, name, event)           # keep the event queued until it waits
                continue
            try:
                request = self.procs[name].send(event) if event[0] != "INIT" else next(self.procs[name])
            except StopIteration:
                continue
            kind, arg = request
            self.waiting[name] = kind
            if kind == "etimer":                       # etimer_set(&et, arg); WAIT
                self.post(arg, name, ("TIMER", None))
            # kind == "wait": just wait for any posted event


def sensing_process(k, log):
    """PROCESS_THREAD(sense): sample every 2 s and post the value to the radio."""
    rng = random.Random(1)
    reading = 0
    while True:
        yield ("etimer", 2.0)                          # PROCESS_WAIT_EVENT_UNTIL(etimer_expired)
        reading += 1
        temp = round(24 + rng.gauss(0, 0.6), 1)
        log.append(f"{k.time:5.1f}s sense : reading #{reading} = {temp} C")
        k.post(0.0, "radio", ("DATA", (reading, temp)))


def radio_process(k, log, loss=0.3):
    """PROCESS_THREAD(radio): unicast to the sink, wait for ACK, retry up to 3 times."""
    rng = random.Random(2)
    stats = {"sent": 0, "acked": 0, "dropped": 0}
    while True:
        event = yield ("wait", None)
        if event[0] != "DATA":
            continue
        seqno, temp = event[1]
        for attempt in range(1, 4):
            stats["sent"] += 1
            if rng.random() > loss:                    # frame and ACK got through
                stats["acked"] += 1
                log.append(f"{k.time:5.1f}s radio : #{seqno} delivered on attempt {attempt}")
                break
            log.append(f"{k.time:5.1f}s radio : #{seqno} no ACK (attempt {attempt})")
            yield ("etimer", 0.1)                      # back off before retrying
        else:
            stats["dropped"] += 1
            log.append(f"{k.time:5.1f}s radio : #{seqno} dropped after 3 attempts")
        k.stats = stats


if __name__ == "__main__":
    k, log = Kernel(), []
    k.start("sense", sensing_process(k, log))
    k.start("radio", radio_process(k, log))
    k.run(until=21.0)
    print("\n".join(log))
    s = k.stats
    print(f"\nframes sent {s['sent']}, delivered {s['acked']}, dropped {s['dropped']}; "
          f"radio duty: {s['sent']} short bursts instead of an always-on receiver")
    print("Protothreads give sequential-looking code with one shared stack - ideal for")
    print("motes with a few kB of RAM.")
