# Course: CSC410 Data Warehousing and Data Mining
# Unit 8: Trust in a network - atomic propagation, distrust, iterative propagation
# Trust matrix T (who trusts whom) and distrust matrix D. Atomic
# propagation operators: direct (T), co-citation (T^T T), transpose trust
# (T^T) and trust coupling (T T^T). Iterative propagation combines them
# for k steps with discount gamma; distrust is propagated one step.
# Run: python3 dm_trust_propagation.py

USERS = ["A", "B", "C", "D", "E"]
TRUST = [("A", "B"), ("B", "C"), ("C", "D"), ("A", "E"), ("E", "D")]
DISTRUST = [("D", "B")]


def matrix(pairs):
    n = len(USERS)
    M = [[0.0] * n for _ in range(n)]
    for a, b in pairs:
        M[USERS.index(a)][USERS.index(b)] = 1.0
    return M


def mul(A, B):
    n = len(A)
    return [[sum(A[i][k] * B[k][j] for k in range(n)) for j in range(n)] for i in range(n)]


def add(A, B, w=1.0):
    return [[a + w * b for a, b in zip(ra, rb)] for ra, rb in zip(A, B)]


def T(A):
    return [list(r) for r in zip(*A)]


def show(name, M):
    print(f"{name}")
    print("      " + "".join(f"{u:>6}" for u in USERS))
    for u, row in zip(USERS, M):
        print(f"   {u:3}" + "".join(f"{v:6.2f}" for v in row))


if __name__ == "__main__":
    Tm, Dm = matrix(TRUST), matrix(DISTRUST)
    # combined atomic operator with weights for direct, co-citation, transpose, coupling
    alpha = (0.4, 0.4, 0.1, 0.1)
    C = add(add(add([[alpha[0] * v for v in r] for r in Tm], mul(T(Tm), Tm), alpha[1]),
                T(Tm), alpha[2]), mul(Tm, T(Tm)), alpha[3])
    show("Direct trust T:", Tm)
    show("Combined one-step propagation C:", C)
    gamma, P, F = 0.5, C, [[0.0] * len(USERS) for _ in USERS]
    for k in range(1, 4):                     # F = sum gamma^k C^k
        F = add(F, P, gamma ** k)
        P = mul(P, C)
    show("Iterative propagation (3 steps, gamma = 0.5):", F)
    dist = mul(F, Dm)                         # one-step distrust: trust someone who distrusts
    final = add(F, dist, -1.0)
    show("After one-step distrust propagation (F - F D):", final)
    a = USERS.index("A")
    print("\nA's predicted trust:", {u: round(final[a][j], 3) for j, u in enumerate(USERS) if u != "A"})
