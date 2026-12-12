# Course: CSC330 Multimedia Computing
# Unit 4: Animation languages and methods of controlling animation
# A tiny scripting language for animation (like the linear-list/ASAS style
# notations): statements create objects and schedule move/scale/colour
# actions over frame ranges; an interpreter builds the scene state for
# every frame (explicit control) and prints a frame-by-frame log.
# Run: python3 mm_animation_language.py

SCRIPT = """
# frame range   command  object  arguments
object ball circle x=0 y=0 size=1 colour=red
object box  square x=10 y=5 size=2 colour=blue
1-10   move   ball  to 10 5
5-10   scale  box   to 4
11-15  colour ball  green
11-20  move   ball  to 0 0
16-20  move   box   to 0 5
"""


def parse(script):
    objects, actions = {}, []
    for line in script.strip().splitlines():
        line = line.split("#")[0].strip()
        if not line:
            continue
        words = line.split()
        if words[0] == "object":
            props = dict(w.split("=") for w in words[3:])
            objects[words[1]] = {"shape": words[2],
                                 **{k: (v if k == "colour" else float(v)) for k, v in props.items()}}
        else:
            a, b = map(int, words[0].split("-"))
            actions.append((a, b, words[1], words[2], words[3:]))
    return objects, actions


def run(objects, actions, last_frame):
    start_state = {}
    for frame in range(1, last_frame + 1):
        for a, b, cmd, name, args in actions:
            if not a <= frame <= b:
                continue
            obj = objects[name]
            key = (a, b, cmd, name)
            if key not in start_state:                       # remember value at start
                start_state[key] = (obj["x"], obj["y"], obj["size"])
            x0, y0, s0 = start_state[key]
            t = (frame - a + 1) / (b - a + 1)
            if cmd == "move":
                tx, ty = float(args[1]), float(args[2])
                obj["x"], obj["y"] = x0 + (tx - x0) * t, y0 + (ty - y0) * t
            elif cmd == "scale":
                obj["size"] = s0 + (float(args[1]) - s0) * t
            elif cmd == "colour":
                obj["colour"] = args[0]
        yield frame, {n: dict(o) for n, o in objects.items()}


if __name__ == "__main__":
    objects, actions = parse(SCRIPT)
    print("objects:", {n: o["shape"] for n, o in objects.items()})
    print("actions:")
    for a in actions:
        print(f"  frames {a[0]:2d}-{a[1]:2d}: {a[2]} {a[3]} {' '.join(a[4])}")
    last = max(b for _, b, *_ in actions)
    print()
    for frame, state in run(objects, actions, last):
        desc = "  ".join(f"{n}:({o['x']:5.1f},{o['y']:4.1f}) s={o['size']:.1f} {o['colour']:5}"
                         for n, o in state.items())
        print(f"frame {frame:2d}  {desc}")
