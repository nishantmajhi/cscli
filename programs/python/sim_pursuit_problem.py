# Course: CSC328 Simulation and Modeling
# Unit 2: Simulation of Continuous Systems - the pursuit problem
# A fighter flying at constant speed always heads straight at a bomber
# whose path is given as a table (Gordon's classic example). Time advances
# in steps of 1 minute; the fighter is out of fuel after 12 minutes.
# Run: python3 sim_pursuit_problem.py

from math import hypot

# Bomber positions (x, y) at t = 0, 1, ..., 12 minutes.
BOMBER = [(100, 0), (110, 3), (120, 6), (129, 10), (140, 15), (149, 20), (158, 26),
          (168, 32), (179, 37), (188, 34), (198, 30), (209, 27), (219, 23)]
FIGHTER_SPEED = 20          # distance per minute
KILL_RANGE = 10             # fighter can fire within this distance


def pursue(xf, yf, speed=FIGHTER_SPEED):
    print(f"{'t':>3} {'bomber':>14} {'fighter':>18} {'distance':>9}")
    for t, (xb, yb) in enumerate(BOMBER):
        dist = hypot(xb - xf, yb - yf)
        print(f"{t:3} ({xb:5.1f},{yb:5.1f}) ({xf:7.2f},{yf:7.2f}) {dist:9.2f}")
        if dist <= KILL_RANGE:
            print(f"Target destroyed at t = {t} minutes.")
            return t
        # Fighter turns towards the bomber's current position and flies 1 minute.
        xf += speed * (xb - xf) / dist
        yf += speed * (yb - yf) / dist
    print("Target escaped: fighter has run out of fuel.")
    return None


def main():
    print("Fighter starts at (0, 50), speed 20 per minute")
    pursue(0.0, 50.0)
    print("\nA slower fighter (speed 15) starting at (0, 50):")
    pursue(0.0, 50.0, speed=15)


if __name__ == "__main__":
    main()
