# Course: CSC328 Simulation and Modeling
# Unit 2: Continuous System Models and Feedback Systems - water tank level
# Tank of area A drains through a valve: A dh/dt = q_in - k sqrt(h).
# Compares an open-loop (fixed inflow) run with a closed-loop controller
# that adjusts the inflow from the error (setpoint - level). Euler's method.
# Run: python3 sim_water_tank_feedback.py

from math import sqrt

AREA = 2.0          # m^2
K_OUT = 0.5         # outflow coefficient: q_out = K_OUT * sqrt(h)  (m^3/min)
SETPOINT = 3.0      # desired level (m)
Q_MAX = 2.0         # pump limit (m^3/min)


def simulate(controller, minutes=60, dt=0.1, leak_at=30):
    h, integral, t, rows = 0.5, 0.0, 0.0, []
    for i in range(round(minutes / dt) + 1):
        t = i * dt
        k = K_OUT * (1.6 if t >= leak_at else 1.0)        # disturbance: extra leak
        error = SETPOINT - h
        integral += error * dt
        q_in = min(Q_MAX, max(0.0, controller(error, integral)))
        if i % round(5 / dt) == 0:
            rows.append((t, h, q_in))
        h = max(0.0, h + dt * (q_in - k * sqrt(h)) / AREA)
    return rows


def main():
    open_loop = lambda e, i: K_OUT * sqrt(SETPOINT)       # inflow tuned for setpoint, no feedback
    p_only = lambda e, i: 0.866 + 1.5 * e                 # proportional feedback
    pi_ctrl = lambda e, i: 0.866 + 1.5 * e + 0.3 * i      # proportional + integral feedback

    runs = [simulate(c) for c in (open_loop, p_only, pi_ctrl)]
    print(f"Setpoint {SETPOINT} m. At t = 30 min a second leak opens (outflow x1.6).")
    print(f"{'t':>4} | {'open loop':^15} | {'P control':^15} | {'PI control':^15}")
    print(f"{'min':>4} | {'h':>6} {'q_in':>7} | {'h':>6} {'q_in':>7} | {'h':>6} {'q_in':>7}")
    for rows in zip(*runs):
        t = rows[0][0]
        cells = " | ".join(f"{h:6.3f} {q:7.3f}" for _, h, q in rows)
        print(f"{t:4.0f} | {cells}")
    print("\nOpen loop cannot react to the leak; P control reduces the error but")
    print("leaves an offset; the integral term removes the steady-state error.")


if __name__ == "__main__":
    main()
