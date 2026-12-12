# Course: CSC327 Cryptography
# Unit 3: Asymmetric Ciphers - Elliptic curve arithmetic and ECDH
# Curve y^2 = x^3 + ax + b over GF(p): lists the points, adds points
# (chord-and-tangent rule), computes kP by double-and-add and runs an
# elliptic-curve Diffie-Hellman exchange.
# Run: python3 crypto_elliptic_curve.py

O = None          # point at infinity (identity element)


class Curve:
    def __init__(self, a, b, p):
        self.a, self.b, self.p = a, b, p
        assert (4 * a ** 3 + 27 * b ** 2) % p != 0, "singular curve"

    def on_curve(self, P):
        if P is O:
            return True
        x, y = P
        return (y * y - (x ** 3 + self.a * x + self.b)) % self.p == 0

    def points(self):
        pts = [O]
        for x in range(self.p):
            rhs = (x ** 3 + self.a * x + self.b) % self.p
            for y in range(self.p):
                if y * y % self.p == rhs:
                    pts.append((x, y))
        return pts

    def neg(self, P):
        return O if P is O else (P[0], (-P[1]) % self.p)

    def add(self, P, Q):
        if P is O:
            return Q
        if Q is O:
            return P
        (x1, y1), (x2, y2) = P, Q
        p = self.p
        if x1 == x2 and (y1 + y2) % p == 0:
            return O                                     # P + (-P) = O
        if P == Q:
            lam = (3 * x1 * x1 + self.a) * pow(2 * y1, -1, p) % p   # tangent
        else:
            lam = (y2 - y1) * pow(x2 - x1, -1, p) % p              # chord
        x3 = (lam * lam - x1 - x2) % p
        y3 = (lam * (x1 - x3) - y1) % p
        return (x3, y3)

    def mul(self, k, P):
        """Double-and-add scalar multiplication."""
        R = O
        while k:
            if k & 1:
                R = self.add(R, P)
            P = self.add(P, P)
            k >>= 1
        return R


def main():
    E = Curve(1, 1, 23)
    pts = E.points()
    print(f"Points on y^2 = x^3 + x + 1 over GF(23): {len(pts)} (including O)")
    print("  ", [p for p in pts if p is not O])
    P, Q = (3, 10), (9, 7)
    print(f"\nP = {P}, Q = {Q}")
    print("P + Q =", E.add(P, Q), "(Stallings: (17, 20))")
    print("2P    =", E.mul(2, P), "(Stallings: (7, 12))")
    print("Multiples of G = (0, 1):")
    G = (0, 1)
    k, R = 1, G
    while R is not O:
        print(f"   {k:2d}G = {R}")
        R = E.add(R, G)
        k += 1
    print(f"   {k:2d}G = O  -> order of G is {k}")

    print("\nECDH on the same curve with G = (0, 1), order", k)
    na, nb = 7, 15
    A, B = E.mul(na, G), E.mul(nb, G)
    print(f"Alice: nA={na}, PA={A}; Bob: nB={nb}, PB={B}")
    print("Alice computes nA*PB =", E.mul(na, B))
    print("Bob   computes nB*PA =", E.mul(nb, A))


if __name__ == "__main__":
    main()
