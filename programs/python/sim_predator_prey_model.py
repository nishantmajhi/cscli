# Course: CSC328 Simulation and Modeling
# Unit 1/2: Differential equations in modelling - Lotka-Volterra predator-prey
#   dx/dt = a x - b x y   (rabbits),   dy/dt = c x y - d y   (foxes)
# Solved with 4th-order Runge-Kutta; prints a table and an ASCII chart of
# both populations, which cycle around the equilibrium (d/c, a/b).
# Run: python3 sim_predator_prey_model.py

A, B, C, D = 1.0, 0.02, 0.01, 0.8


def f(state):
    x, y = state
    return (A * x - B * x * y, C * x * y - D * y)


def rk4(state, h):
    k1 = f(state)
    k2 = f([s + h / 2 * k for s, k in zip(state, k1)])
    k3 = f([s + h / 2 * k for s, k in zip(state, k2)])
    k4 = f([s + h * k for s, k in zip(state, k3)])
    return [s + h / 6 * (p + 2 * q + 2 * r + w) for s, p, q, r, w in zip(state, k1, k2, k3, k4)]


def main():
    state, h = [100.0, 20.0], 0.01
    rows = []
    for i in range(3001):                       # 30 time units
        if i % 50 == 0:
            rows.append((i * h, *state))
        state = rk4(state, h)
    print(f"a={A}, b={B}, c={C}, d={D}; start with 100 rabbits, 20 foxes")
    print(f"Equilibrium: rabbits = d/c = {D / C:.0f}, foxes = a/b = {A / B:.0f}\n")
    print(f"{'t':>5} {'rabbits':>8} {'foxes':>7}   R = rabbits, F = foxes (scale 1 char = 5)")
    for t, x, y in rows:
        line = [" "] * 60
        line[min(59, int(x / 5))] = "R"
        line[min(59, int(y / 5))] = "F" if line[min(59, int(y / 5))] == " " else "*"
        print(f"{t:5.1f} {x:8.1f} {y:7.1f}   |{''.join(line)}")
    print("\nFoxes peak after rabbits: the predator population lags the prey.")


if __name__ == "__main__":
    main()
