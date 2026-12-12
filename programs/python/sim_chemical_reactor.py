# Course: CSC328 Simulation and Modeling
# Unit 2: Simulation of Continuous Systems - a chemical reactor
# Reaction C1 + C2 <-> C3 (forward rate k1, backward rate k2), Gordon's model:
#   dc1/dt = k2 c3 - k1 c1 c2,  dc2/dt = k2 c3 - k1 c1 c2,
#   dc3/dt = 2 k1 c1 c2 - 2 k2 c3.
# Integrated with Euler's method and with 4th-order Runge-Kutta.
# Run: python3 sim_chemical_reactor.py

K1, K2 = 0.008, 0.002


def derivatives(c):
    c1, c2, c3 = c
    forward, backward = K1 * c1 * c2, K2 * c3
    return [backward - forward, backward - forward, 2 * forward - 2 * backward]


def euler_step(c, dt):
    d = derivatives(c)
    return [x + dt * dx for x, dx in zip(c, d)]


def rk4_step(c, dt):
    k1 = derivatives(c)
    k2 = derivatives([x + dt / 2 * k for x, k in zip(c, k1)])
    k3 = derivatives([x + dt / 2 * k for x, k in zip(c, k2)])
    k4 = derivatives([x + dt * k for x, k in zip(c, k3)])
    return [x + dt / 6 * (a + 2 * b + 2 * cc + d) for x, a, b, cc, d in zip(c, k1, k2, k3, k4)]


def run(step, dt, t_end=30.0, report_every=3.0):
    c, t, rows = [50.0, 25.0, 0.0], 0.0, []
    rows.append((t, c))
    every = round(report_every / dt)
    for i in range(1, round(t_end / dt) + 1):
        c = step(c, dt)
        t = i * dt
        if i % every == 0:
            rows.append((t, c))
    return rows


def main():
    print(f"k1 = {K1}, k2 = {K2}, initial c1 = 50, c2 = 25, c3 = 0")
    euler = run(euler_step, 0.1)
    rk = run(rk4_step, 0.1)
    fine = run(euler_step, 0.001)
    print(f"{'t':>5} | {'Euler dt=0.1':^23} | {'RK4 dt=0.1':^23} | {'Euler dt=0.001 c3':>17}")
    print(f"{'':5} | {'c1':>7}{'c2':>8}{'c3':>8} | {'c1':>7}{'c2':>8}{'c3':>8} |")
    for (t, e), (_, r), (_, f) in zip(euler, rk, fine):
        print(f"{t:5.1f} | {e[0]:7.2f}{e[1]:8.2f}{e[2]:8.2f} | {r[0]:7.2f}{r[1]:8.2f}{r[2]:8.2f} |"
              f" {f[2]:17.3f}")
    c1, c2, c3 = rk[-1][1]
    print(f"\nAt t = 30: k1*c1*c2 = {K1 * c1 * c2:.3f}, k2*c3 = {K2 * c3:.3f}"
          " (nearly equal: close to equilibrium)")
    print("Euler with a large step drifts from RK4; a small step agrees with it.")


if __name__ == "__main__":
    main()
