# Course: CSC331 Wireless Networking
# Unit 7: Concepts of RFID - tag anti-collision protocols
# A reader must identify many passive tags that answer on one channel.
# Simulates framed slotted ALOHA (fixed frame size and dynamic frame size
# with the Schoute estimate 2.39 x collisions) and the binary tree (query
# tree) protocol on tag IDs, comparing the slots needed and the efficiency.
# Run: python3 wn_rfid_anti_collision.py

import random


def framed_aloha(n_tags, frame, rng, dynamic=False):
    remaining, slots, frames = n_tags, 0, 0
    while remaining:
        counts = [0] * frame
        for _ in range(remaining):
            counts[rng.randrange(frame)] += 1
        single = counts.count(1)
        coll = sum(1 for c in counts if c > 1)
        remaining -= single                       # identified tags are silenced
        slots += frame
        frames += 1
        if dynamic:                               # next frame sized to the estimated backlog
            frame = max(1, round(2.39 * coll))
        if slots > 100000:                        # practically never finishes
            return None, frames
    return slots, frames


def query_tree(ids, bits):
    """Reader queries prefixes; tags whose ID starts with the prefix answer."""
    stack, slots, idle, coll = [""], 0, 0, 0
    found = []
    while stack:
        prefix = stack.pop()
        answering = [t for t in ids if t.startswith(prefix)]
        slots += 1
        if not answering:
            idle += 1
        elif len(answering) == 1:
            found.append(answering[0])
        else:
            coll += 1
            stack += [prefix + "1", prefix + "0"]    # split on the next bit
    return slots, idle, coll, sorted(found)


if __name__ == "__main__":
    rng = random.Random(4)
    print(f"{'tags':>5} {'FSA frame 16':>13} {'FSA frame 64':>13} {'dynamic FSA':>12} {'query tree':>11}")
    for n in (10, 50, 100, 200):
        ids = [format(v, "016b") for v in rng.sample(range(2 ** 16), n)]
        a, _ = framed_aloha(n, 16, rng)
        b, _ = framed_aloha(n, 64, rng)
        c, _ = framed_aloha(n, 16, rng, dynamic=True)
        d, idle, coll, found = query_tree(ids, 16)
        assert found == sorted(ids)
        cell = lambda v: f"{v:13d}" if v is not None else f"{'>100000':>13}"
        print(f"{n:5d} {cell(a)} {cell(b)} {c:12d} {d:11d}")
    print("\n(slots needed to read all tags; ideal ALOHA efficiency is 1/e = 36.8%,")
    print(" so about 2.7 slots per tag; the query tree needs about 2.9 slots per tag")
    print(" but is deterministic and never starves a tag; a fixed frame much smaller")
    print(" than the tag population collapses, which dynamic frame sizing avoids)")
    ids = ["0010", "0111", "1010", "1011"]
    slots, idle, coll, found = query_tree(ids, 4)
    print(f"\nquery tree on {ids}: {slots} queries ({coll} collisions, {idle} idle) -> {found}")
