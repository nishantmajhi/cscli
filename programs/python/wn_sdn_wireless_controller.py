# Course: CSC331 Wireless Networking
# Unit 7: Introduction to software defined wireless networks
# A logically centralized controller holds the global view of access points
# and their load, installs match/action flow rules in each AP's flow table,
# steers clients to lightly loaded APs, and performs a handover by
# rewriting flows when a client moves - the control plane separated from
# the data plane (OpenFlow style).
# Run: python3 wn_sdn_wireless_controller.py

import math


class AccessPoint:
    def __init__(self, name, pos, capacity):
        self.name, self.pos, self.capacity = name, pos, capacity
        self.flows = []                       # (match, action) rules, data plane only

    def forward(self, packet):
        for match, action in self.flows:
            if all(packet.get(k) == v for k, v in match.items()):
                return action
        return "send to controller (table miss)"


class Controller:
    def __init__(self, aps):
        self.aps = {a.name: a for a in aps}
        self.assoc = {}                       # client -> (ap, demand Mbit/s)

    def load(self, ap):
        return sum(d for a, d in self.assoc.values() if a == ap)

    def choose_ap(self, pos, demand):
        """Global view: nearest APs in range, prefer the one with most spare capacity."""
        cands = [a for a in self.aps.values() if math.dist(a.pos, pos) <= 60]
        return max(cands, key=lambda a: (a.capacity - self.load(a.name) - demand,
                                         -math.dist(a.pos, pos))).name

    def install(self, client, ap):
        for a in self.aps.values():            # remove stale rules everywhere
            a.flows = [f for f in a.flows if f[0].get("dst") != client]
        self.aps[ap].flows.append(({"dst": client}, f"output wlan0 -> {client}"))
        self.aps[ap].flows.append(({"src": client}, "output uplink -> gateway"))

    def join(self, client, pos, demand):
        ap = self.choose_ap(pos, demand)
        self.assoc[client] = (ap, demand)
        self.install(client, ap)
        return ap

    def report(self):
        for a in self.aps.values():
            users = [c for c, (x, _) in self.assoc.items() if x == a.name]
            print(f"    {a.name}: load {self.load(a.name):5.1f}/{a.capacity} Mbit/s  clients {users}")


if __name__ == "__main__":
    aps = [AccessPoint("AP1", (0, 0), 100), AccessPoint("AP2", (50, 0), 100), AccessPoint("AP3", (100, 0), 50)]
    ctl = Controller(aps)
    clients = [("phone1", (5, 5), 20), ("laptop1", (10, -5), 40), ("tv", (20, 10), 30),
               ("laptop2", (25, 0), 40), ("phone2", (45, 5), 10), ("tablet", (80, 0), 15)]
    print("association decisions by the controller (load-aware, not just strongest signal):")
    for name, pos, d in clients:
        print(f"  {name:8} at {pos} wants {d:3d} Mbit/s -> {ctl.join(name, pos, d)}")
    ctl.report()
    print("\nAP2 flow table:")
    for m, a in aps[1].flows:
        print(f"    match {m} -> {a}")
    print("packet to tablet at AP1:", aps[0].forward({"dst": "tablet"}))

    print("\nhandover: phone2 walks from (45, 5) to (95, 0)")
    old = ctl.assoc["phone2"][0]
    ctl.assoc["phone2"] = (ctl.choose_ap((95, 0), 10), 10)
    ctl.install("phone2", ctl.assoc["phone2"][0])
    print(f"  controller rewrites flows: {old} -> {ctl.assoc['phone2'][0]}")
    print(f"  packet to phone2 at {old}:", ctl.aps[old].forward({"dst": "phone2"}))
    new = ctl.assoc["phone2"][0]
    print(f"  packet to phone2 at {new}:", ctl.aps[new].forward({"dst": "phone2"}))
    ctl.report()
