# Course: CSC327 Cryptography
# Unit 2: Finite Fields - Modular arithmetic
# Addition and multiplication tables mod n, fast modular exponentiation by
# square-and-multiply (with a trace), and which elements have inverses.
# Run: python3 crypto_modular_arithmetic.py

from math import gcd


def table(n, op, symbol):
    print(f"{symbol} mod {n}:")
    print("    " + " ".join(f"{j:2d}" for j in range(n)))
    for i in range(n):
        print(f" {i:2d} " + " ".join(f"{op(i, j) % n:2d}" for j in range(n)))


def power_mod(base, exp, mod, trace=False):
    """Left-to-right square-and-multiply over the bits of exp."""
    result = 1
    for bit in bin(exp)[2:]:
        result = result * result % mod            # square
        if bit == "1":
            result = result * base % mod          # multiply
        if trace:
            print(f"   bit {bit}: result = {result}")
    return result


def main():
    n = 8
    table(n, lambda a, b: a + b, "+")
    print()
    table(n, lambda a, b: a * b, "x")
    units = [a for a in range(1, n) if gcd(a, n) == 1]
    print(f"\nElements of Z_{n} with a multiplicative inverse:", units)
    for a in units:
        inv = next(x for x in range(1, n) if a * x % n == 1)
        print(f"   {a}^-1 = {inv}")

    print("\nProperties: (a+b) mod n = ((a mod n)+(b mod n)) mod n, e.g.",
          (11 + 15) % 8, "=", ((11 % 8) + (15 % 8)) % 8)
    print("Negative numbers: -11 mod 7 =", -11 % 7)

    print("\nSquare-and-multiply 7^560 mod 561:")
    r = power_mod(7, 560, 561, trace=True)
    print("   result =", r, "  built-in pow():", pow(7, 560, 561))
    print("88^7 mod 187 =", power_mod(88, 7, 187), "(Stallings RSA example: 11)")


if __name__ == "__main__":
    main()
