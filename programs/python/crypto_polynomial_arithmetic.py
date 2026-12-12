# Course: CSC327 Cryptography
# Unit 2: Finite Fields - Polynomial arithmetic over GF(p)
# Polynomials are lists of coefficients (lowest degree first). Shows
# addition, multiplication, long division and the Euclidean gcd with
# coefficients reduced mod p.
# Run: python3 crypto_polynomial_arithmetic.py


def trim(a):
    while len(a) > 1 and a[-1] == 0:
        a = a[:-1]
    return a


def to_str(a):
    terms = []
    for i in range(len(a) - 1, -1, -1):
        c = a[i]
        if c == 0:
            continue
        coef = "" if (c == 1 and i > 0) else str(c)
        terms.append(coef + ("" if i == 0 else "x" if i == 1 else f"x^{i}"))
    return " + ".join(terms) or "0"


def add(a, b, p):
    n = max(len(a), len(b))
    return trim([((a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)) % p for i in range(n)])


def sub(a, b, p):
    return add(a, [(-c) % p for c in b], p)


def mul(a, b, p):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] = (out[i + j] + x * y) % p
    return trim(out)


def divmod_poly(a, b, p):
    a, b = trim(a[:]), trim(b)
    q = [0] * max(1, len(a) - len(b) + 1)
    inv_lead = pow(b[-1], -1, p)
    while len(a) >= len(b) and a != [0]:
        shift = len(a) - len(b)
        coef = a[-1] * inv_lead % p
        q[shift] = coef
        a = sub(a, [0] * shift + [coef * c % p for c in b], p)
    return trim(q), a


def gcd(a, b, p):
    while trim(b) != [0]:
        a, b = b, divmod_poly(a, b, p)[1]
    inv = pow(a[-1], -1, p)
    return [c * inv % p for c in a]        # make it monic


def main():
    p = 2
    f = [1, 1, 0, 0, 0, 1, 1, 1]           # x^7 + x^6 + x^5 + x + 1
    g = [1, 1, 1, 0, 1]                    # x^4 + x^2 + x + 1
    print(f"Over GF({p}):")
    print("  f      =", to_str(f))
    print("  g      =", to_str(g))
    print("  f + g  =", to_str(add(f, g, p)))
    print("  f x g  =", to_str(mul(f, g, p)))
    q, r = divmod_poly(f, g, p)
    print("  f / g  = quotient", to_str(q), ", remainder", to_str(r))

    p = 7
    a = [3, 0, 5, 1]       # x^3 + 5x^2 + 3
    b = [2, 1]             # x + 2
    print(f"\nOver GF({p}):")
    q, r = divmod_poly(a, b, p)
    print(f"  ({to_str(a)}) / ({to_str(b)}) = {to_str(q)} remainder {to_str(r)}")
    print("  check q*b + r =", to_str(add(mul(q, b, p), r, p)))

    a = [1, 0, 1, 0, 1, 1, 0, 1, 1]        # coefficients of x^0 .. x^8
    b = [1, 1, 0, 1, 1, 0, 1, 1]           # coefficients of x^0 .. x^7
    print("\nEuclid gcd over GF(2):")
    print("  a   =", to_str(a))
    print("  b   =", to_str(b))
    print("  gcd =", to_str(gcd(a, b, 2)))


if __name__ == "__main__":
    main()
