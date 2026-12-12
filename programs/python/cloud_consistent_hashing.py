# Course: CSC481 Introduction to Cloud Computing
# Unit 1: Cloud storage - distributing objects over storage nodes
# Compares modulo hashing with consistent hashing (a hash ring with
# virtual nodes) when a node is added or removed: how evenly keys spread
# and how many keys must move. Also shows the N successor replicas of a key.
# Run: python3 cloud_consistent_hashing.py

import bisect
import hashlib


def h(s):
    return int(hashlib.md5(s.encode()).hexdigest()[:8], 16)     # 32-bit position


class Ring:
    def __init__(self, nodes, vnodes=100):
        self.vnodes, self.ring, self.owner = vnodes, [], {}
        for n in nodes:
            self.add(n)

    def add(self, node):
        for v in range(self.vnodes):
            p = h(f"{node}#{v}")
            bisect.insort(self.ring, p)
            self.owner[p] = node

    def remove(self, node):
        self.ring = [p for p in self.ring if self.owner[p] != node]

    def lookup(self, key, replicas=1):
        """Walk clockwise from the key's position, collecting distinct nodes."""
        i = bisect.bisect(self.ring, h(key)) % len(self.ring)
        out = []
        while len(out) < replicas:
            n = self.owner[self.ring[i]]
            if n not in out:
                out.append(n)
            i = (i + 1) % len(self.ring)
        return out


def spread(assign, nodes):
    counts = {n: 0 for n in nodes}
    for n in assign.values():
        counts[n] += 1
    return counts


if __name__ == "__main__":
    keys = [f"user{i}/photo{i % 7}.jpg" for i in range(10000)]
    nodes = ["node-A", "node-B", "node-C", "node-D"]

    mod = {k: nodes[h(k) % len(nodes)] for k in keys}
    mod5 = {k: (nodes + ["node-E"])[h(k) % 5] for k in keys}
    moved = sum(mod[k] != mod5[k] for k in keys)
    print(f"modulo hashing, 4 -> 5 nodes: {moved} of {len(keys)} keys move ({moved / len(keys):.0%})")

    for vn in (1, 100):
        ring = Ring(nodes, vn)
        before = {k: ring.lookup(k)[0] for k in keys}
        ring.add("node-E")
        after = {k: ring.lookup(k)[0] for k in keys}
        moved = sum(before[k] != after[k] for k in keys)
        print(f"\nconsistent hashing, {vn} virtual node(s) per server:")
        print("  load with 4 nodes:", spread(before, nodes))
        print("  load with 5 nodes:", spread(after, nodes + ["node-E"]))
        print(f"  keys moved when adding node-E: {moved} ({moved / len(keys):.0%}, ideal 20%)")
        wrong = sum(before[k] != after[k] and after[k] != "node-E" for k in keys)
        print(f"  keys that moved somewhere other than node-E: {wrong}")

    ring = Ring(nodes)
    print("\n3 replicas of some objects (successor nodes on the ring):")
    for k in keys[:4]:
        print(f"  {k:18} -> {ring.lookup(k, 3)}")
    ring.remove("node-B")
    print("after node-B fails, reads go to the next replica:")
    for k in keys[:4]:
        print(f"  {k:18} -> {ring.lookup(k, 3)}")
