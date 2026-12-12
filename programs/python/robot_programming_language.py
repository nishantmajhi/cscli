# Course: CSC382 Automation and Robotics
# Unit 4: Robot programming languages - a tiny VAL-style interpreter
# Interprets a teach-pendant style program (HERE/POINT, MOVE, MOVES,
# APPROACH, DEPART, OPENI/CLOSEI, SPEED, LOOP) for a pick-and-place task
# on a simulated Cartesian robot and prints the motion log.
# Run: python3 robot_programming_language.py

import math

PROGRAM = """\
; pick parts from the feeder and stack them on the pallet
POINT feeder = 100, 200, 50
POINT pallet = 400, 150, 20
SPEED 50
OPENI
LOOP 3
  APPROACH feeder, 80
  MOVES feeder
  CLOSEI
  DEPART 80
  APPROACH pallet, 80
  MOVES pallet
  OPENI
  DEPART 80
  SHIFT pallet BY 0, 0, 25
ENDLOOP
MOVE home
"""


class Robot:
    def __init__(self):
        self.pos, self.speed, self.gripper = [0.0, 0.0, 300.0], 100, "open"
        self.points = {"home": [0.0, 0.0, 300.0]}
        self.time = 0.0

    def go(self, target, how):
        d = math.dist(self.pos, target)
        self.time += d / (5.0 * self.speed)          # 5 mm/s per speed unit
        self.pos = list(target)
        print(f"  {how:6} to ({target[0]:5.0f},{target[1]:5.0f},{target[2]:5.0f})"
              f"  dist {d:6.1f} mm  t={self.time:6.2f}s")


def run(src):
    r = Robot()
    lines = [l.split(";")[0].strip() for l in src.splitlines()]
    lines = [l for l in lines if l]

    def execute(block):
        i = 0
        while i < len(block):
            op, _, arg = block[i].partition(" ")
            op = op.upper()
            if op == "LOOP":
                depth, j = 1, i + 1
                while depth:
                    w = block[j].split()[0].upper()
                    depth += (w == "LOOP") - (w == "ENDLOOP")
                    j += 1
                for k in range(int(arg)):
                    print(f" -- loop pass {k + 1}")
                    execute(block[i + 1:j - 1])
                i = j
                continue
            if op == "POINT":
                name, vals = arg.split("=")
                r.points[name.strip()] = [float(v) for v in vals.split(",")]
            elif op == "SPEED":
                r.speed = int(arg)
            elif op in ("MOVE", "MOVES"):        # joint / straight-line move
                r.go(r.points[arg.strip()], op)
            elif op == "APPROACH":
                name, dz = [a.strip() for a in arg.split(",")]
                p = r.points[name]
                r.go([p[0], p[1], p[2] + float(dz)], op)
            elif op == "DEPART":
                r.go([r.pos[0], r.pos[1], r.pos[2] + float(arg)], op)
            elif op in ("OPENI", "CLOSEI"):
                r.gripper = "open" if op == "OPENI" else "closed"
                print(f"  gripper {r.gripper}")
            elif op == "SHIFT":
                name, offs = arg.split(" BY ")
                d = [float(v) for v in offs.split(",")]
                r.points[name] = [a + b for a, b in zip(r.points[name], d)]
            else:
                raise SyntaxError(f"unknown instruction {op}")
            i += 1
    execute(lines)
    print(f"Program finished in {r.time:.2f} s, gripper {r.gripper}")


if __name__ == "__main__":
    print("Program:\n" + PROGRAM)
    run(PROGRAM)
