# Course: CSC328 Simulation and Modeling
# Unit 2: Continuous System Models / Analog Methods - automobile wheel suspension
# Gordon's mass-spring-damper model M x'' + D x' + K x = K F(t): the second
# order equation is split into two first-order ones, exactly as an analog
# computer would wire two integrators. Shows under-, critical and over-damping.
# Run: python3 sim_automobile_suspension.py

from math import sqrt

M, K = 1.0, 400.0                     # mass, spring constant
CRITICAL = 2 * sqrt(K * M)            # critical damping D = 2 sqrt(KM) = 40


def simulate(damping, t_end=0.6, dt=0.0005, report=0.05):
    """Step input: the wheel hits a 1 cm kerb at t = 0 (F = 1)."""
    x, v, rows = 0.0, 0.0, []
    every = round(report / dt)
    for i in range(round(t_end / dt) + 1):
        if i % every == 0:
            rows.append((i * dt, x))
        a = (K * 1.0 - damping * v - K * x) / M     # x'' from the model
        v += a * dt                                  # first integrator: x'' -> x'
        x += v * dt                                  # second integrator: x' -> x
    return rows


def main():
    ratios = [0.1, 0.5, 1.0, 2.0]
    runs = [simulate(z * CRITICAL) for z in ratios]
    print(f"M = {M}, K = {K}, critical damping D = 2*sqrt(KM) = {CRITICAL:.0f}")
    print("Body displacement x(t) after a unit step (damping ratio zeta = D / critical):")
    print(f"{'t':>5} " + " ".join(f"{'zeta=' + str(z):>9}" for z in ratios))
    for rows in zip(*runs):
        print(f"{rows[0][0]:5.2f} " + " ".join(f"{x:9.4f}" for _, x in rows))

    print("\nPlot of zeta = 0.1 (under-damped: oscillates around 1):")
    for t, x in simulate(0.1 * CRITICAL, report=0.025):
        col = int(x * 25)
        print(f"  {t:5.3f} |" + " " * col + "*")
    print("zeta < 1 overshoots and oscillates, zeta = 1 is the fastest without")
    print("overshoot, zeta > 1 is sluggish: designers choose zeta about 0.3-0.7.")


if __name__ == "__main__":
    main()
