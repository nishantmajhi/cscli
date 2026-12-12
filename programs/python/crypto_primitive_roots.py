# Course: CSC327 Cryptography
# Unit 3: Number Theory - Order of an element and primitive roots
# Prints the table of powers a^i mod p, the order of each element, and finds
# all primitive roots (generators) of Z_p* with the fast test
# g^((p-1)/q) != 1 for every prime q dividing p-1.
# Run: python3 crypto_primitive_roots.py


def prime_factors(n):
    fs, d = [], 2
    while d * d <= n:
        if n % d == 0:
            fs.append(d)
            while n % d == 0:
                n //= d
        d += 1
    if n > 1:
        fs.append(n)
    return fs


def order(a, p):
    x, k = a % p, 1
    while x != 1:
        x = x * a % p
        k += 1
    return k


def is_primitive_root(g, p):
    return all(pow(g, (p - 1) // q, p) != 1 for q in prime_factors(p - 1))


def main():
    p = 19
    print(f"Powers a^i mod {p}:")
    print("  a\\i " + " ".join(f"{i:2d}" for i in range(1, p)) + "  order")
    for a in range(1, p):
        row = " ".join(f"{pow(a, i, p):2d}" for i in range(1, p))
        print(f"  {a:2d}  {row}   {order(a, p):2d}")
    roots = [g for g in range(1, p) if is_primitive_root(g, p)]
    print(f"\nPrimitive roots of {p}: {roots}  (there are phi(p-1) = {len(roots)})")

    for p in (23, 71, 7919):
        g = next(g for g in range(2, p) if is_primitive_root(g, p))
        print(f"Smallest primitive root of {p}: {g}")


if __name__ == "__main__":
    main()
