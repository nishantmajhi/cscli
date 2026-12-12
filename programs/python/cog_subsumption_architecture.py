# Course: CSC385 Cognitive Science
# Unit 5: Architecture for intelligent agents / modularity - Brooks'
# subsumption architecture: a robot controlled by layered behaviours
# (avoid obstacles > follow light > wander). Higher-priority layers
# suppress lower ones; no central world model is used. Prints which layer
# controls each step of a run in a small arena.
# Run: python3 cog_subsumption_architecture.py

import math
import random

OBSTACLES = [(5, 5, 1.5), (9, 2, 1.0), (3, 9, 1.2)]       # circles (x, y, radius)
LIGHT = (12.0, 11.0)
ARENA = 14.0


def sense(x, y, heading):
    """Range sensor: distance to nearest obstacle/wall straight ahead (max 3)."""
    for d in [k * 0.1 for k in range(1, 31)]:
        px, py = x + d * math.cos(heading), y + d * math.sin(heading)
        if not (0 <= px <= ARENA and 0 <= py <= ARENA):
            return d
        if any(math.hypot(px - ox, py - oy) < r for ox, oy, r in OBSTACLES):
            return d
    return 3.0


# Each behaviour returns a turn command or None (= "no opinion, let lower layers act")
def avoid(x, y, h, rng):
    if sense(x, y, h) < 1.0:
        left, right = sense(x, y, h + 0.8), sense(x, y, h - 0.8)
        return 0.8 if left >= right else -0.8
    return None


def seek_light(x, y, h, rng):
    bearing = math.atan2(LIGHT[1] - y, LIGHT[0] - x)
    err = (bearing - h + math.pi) % (2 * math.pi) - math.pi
    if math.hypot(LIGHT[0] - x, LIGHT[1] - y) < 8:          # light visible within 8 m
        return max(-0.4, min(0.4, err))
    return None


def wander(x, y, h, rng):
    return rng.uniform(-0.3, 0.3)


LAYERS = [("avoid", avoid), ("seek-light", seek_light), ("wander", wander)]


if __name__ == "__main__":
    rng = random.Random(6)
    x, y, h = 1.0, 1.0, 0.3
    counts = {name: 0 for name, _ in LAYERS}
    for t in range(200):
        for name, behaviour in LAYERS:                 # highest priority first
            turn = behaviour(x, y, h, rng)
            if turn is not None:                       # this layer subsumes the rest
                break
        counts[name] += 1
        h += turn
        x += 0.25 * math.cos(h)
        y += 0.25 * math.sin(h)
        x, y = max(0.0, min(ARENA, x)), max(0.0, min(ARENA, y))
        dist = math.hypot(LIGHT[0] - x, LIGHT[1] - y)
        if t % 10 == 0 or dist < 0.5:
            print(f"t={t:3d} pos=({x:5.2f},{y:5.2f}) layer={name:10} light dist={dist:5.2f}")
        if dist < 0.5:
            print(f"reached the light after {t + 1} steps")
            break
    print("steps controlled by each layer:", counts)
    hit = any(math.hypot(x - ox, y - oy) < r for ox, oy, r in OBSTACLES)
    print("final position inside an obstacle:", hit)
