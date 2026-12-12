# Course: CSC382 Automation and Robotics
# Unit 5: Process control - On-off (two-position) control with hysteresis
# A heater keeps an oven near a set point. Without a dead band the relay
# chatters; with a differential gap it switches less but the temperature
# oscillates more. Prints switching counts and an ASCII trace.
# Run: python3 robot_on_off_control.py

SET, AMBIENT, DT = 150.0, 25.0, 1.0
HEAT_RATE, LOSS = 4.0, 0.02          # deg/s when on, loss coefficient


def simulate(gap, steps=300):
    temp, on, switches, trace = AMBIENT, False, 0, []
    for _ in range(steps):
        new = on
        if temp < SET - gap / 2:
            new = True
        elif temp > SET + gap / 2:
            new = False
        if new != on:
            switches += 1
        on = new
        temp += DT * ((HEAT_RATE if on else 0) - LOSS * (temp - AMBIENT))
        trace.append((temp, on))
    return trace, switches


if __name__ == "__main__":
    for gap in (0.0, 4.0, 10.0):
        trace, sw = simulate(gap)
        tail = [t for t, _ in trace[150:]]
        print(f"Differential gap {gap:4.1f} C: {sw:3} switchings,"
              f" steady band {min(tail):6.1f} .. {max(tail):6.1f} C")
    trace, _ = simulate(10.0)
    print("\nTrace with 10 C gap (t = 120..170 s); each * = 1 C above 140, H = heater on")
    for t in range(120, 170, 2):
        temp, on = trace[t]
        print(f"  t={t:3} {temp:6.1f} {'H' if on else ' '} " + "*" * max(0, int(temp - 140)))
