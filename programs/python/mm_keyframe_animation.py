# Course: CSC330 Multimedia Computing
# Unit 4: Computer-based animation - keyframes, in-betweening and easing
# Generates in-between frames from keyframes with linear, ease-in-out
# (smoothstep) and cubic Bezier motion paths, prints the positions per
# frame and renders a few frames of a bouncing ball as ASCII art.
# Run: python3 mm_keyframe_animation.py

import math

FPS = 12


def lerp(a, b, t):
    return a + (b - a) * t


def ease_in_out(t):
    return t * t * (3 - 2 * t)              # smoothstep: slow start and stop


def bezier(p0, p1, p2, p3, t):
    u = 1 - t
    return tuple(u ** 3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t ** 3 * d
                 for a, b, c, d in zip(p0, p1, p2, p3))


def interpolate(keys, frame, easing=lambda t: t):
    """keys: list of (frame, (x, y)); piecewise interpolation between keys."""
    for (f0, p0), (f1, p1) in zip(keys, keys[1:]):
        if f0 <= frame <= f1:
            t = easing((frame - f0) / (f1 - f0))
            return tuple(lerp(a, b, t) for a, b in zip(p0, p1))
    return keys[-1][1]


def render(pos, w=40, h=10):
    x, y = round(pos[0]), round(pos[1])
    rows = []
    for r in range(h - 1, -1, -1):
        rows.append("|" + "".join("O" if (c, r) == (x, y) else " " for c in range(w)) + "|")
    return "\n".join(rows) + "\n+" + "-" * w + "+"


if __name__ == "__main__":
    keys = [(0, (0.0, 0.0)), (12, (20.0, 8.0)), (24, (39.0, 0.0))]
    print(f"{'frame':>5} {'time':>6} {'linear':>14} {'ease-in-out':>14} {'bezier':>14}")
    for f in range(0, 25, 2):
        lin = interpolate(keys, f)
        eio = interpolate(keys, f, ease_in_out)
        bz = bezier((0, 0), (10, 15), (30, 15), (39, 0), f / 24)
        fmt = lambda p: f"({p[0]:5.1f},{p[1]:5.1f})"
        print(f"{f:5d} {f / FPS:5.2f}s {fmt(lin):>14} {fmt(eio):>14} {fmt(bz):>14}")

    print("\nBouncing ball (decaying |cos| height), frames 0, 3, 6, 9:")
    for f in (0, 3, 6, 9):
        t = f / FPS
        pos = (3 * f + 2, 9 * abs(math.cos(math.pi * t * 1.5)) * math.exp(-0.6 * t))
        print(f"frame {f}  t={t:.2f}s  ball at ({pos[0]:.0f}, {pos[1]:.1f})")
        print(render(pos))
