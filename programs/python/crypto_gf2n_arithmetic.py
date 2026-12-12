# Course: CSC327 Cryptography
# Unit 2: Finite Fields - Galois field GF(2^n) arithmetic
# Elements are bit patterns (polynomials over GF(2)); addition is XOR and
# multiplication is reduced modulo an irreducible polynomial. Shows GF(2^3)
# tables and the AES field GF(2^8) with m(x) = x^8 + x^4 + x^3 + x + 1.
# Run: python3 crypto_gf2n_arithmetic.py


def gf_mul(a, b, mod, n):
    """Shift-and-add multiplication, reducing whenever degree reaches n."""
    result = 0
    while b:
        if b & 1:
            result ^= a
        b >>= 1
        a <<= 1
        if a & (1 << n):
            a ^= mod
    return result


def gf_inverse(a, mod, n):
    """Extended Euclid on polynomials over GF(2)."""
    def deg(x):
        return x.bit_length() - 1
    r0, r1, s0, s1 = mod, a, 0, 1
    while r1:
        q = 0
        r = r0
        while r and deg(r) >= deg(r1):
            shift = deg(r) - deg(r1)
            q ^= 1 << shift
            r ^= r1 << shift
        r0, r1 = r1, r
        # s0 - q*s1 (carry-less multiplication, no reduction needed here)
        prod = 0
        qq, ss = q, s1
        while qq:
            if qq & 1:
                prod ^= ss
            qq >>= 1
            ss <<= 1
        s0, s1 = s1, s0 ^ prod
    return s0 & ((1 << n) - 1)


def poly(x):
    terms = [("1" if i == 0 else "x" if i == 1 else f"x^{i}")
             for i in range(x.bit_length() - 1, -1, -1) if x >> i & 1]
    return " + ".join(terms) or "0"


def main():
    n, mod = 3, 0b1011                      # x^3 + x + 1
    print("GF(2^3) with m(x) = x^3 + x + 1")
    print("Multiplication table:")
    print("     " + " ".join(f"{j:03b}" for j in range(8)))
    for i in range(8):
        print(f" {i:03b} " + " ".join(f"{gf_mul(i, j, mod, n):03b}" for j in range(8)))
    print("Inverses:", {f"{a:03b}": f"{gf_inverse(a, mod, n):03b}" for a in range(1, 8)})

    n, mod = 8, 0x11B
    a, b = 0x57, 0x83
    print("\nAES field GF(2^8), m(x) = x^8 + x^4 + x^3 + x + 1")
    print(f"  {a:02X} = {poly(a)}")
    print(f"  {b:02X} = {poly(b)}")
    print(f"  {a:02X} + {b:02X} = {a ^ b:02X}  (XOR)")
    p = gf_mul(a, b, mod, n)
    print(f"  {a:02X} x {b:02X} = {p:02X} = {poly(p)}  (FIPS-197 says C1)")
    inv = gf_inverse(0x53, mod, n)
    print(f"  inverse of 53 = {inv:02X} (expected CA), check: {gf_mul(0x53, inv, mod, n):02X}")
    powers, x = [], 1
    for _ in range(10):
        powers.append(x)
        x = gf_mul(x, 3, mod, n)
    print("  Powers of generator 03:", " ".join(f"{v:02X}" for v in powers))


if __name__ == "__main__":
    main()
