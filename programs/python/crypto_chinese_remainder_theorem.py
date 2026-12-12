# Course: CSC327 Cryptography
# Unit 3: Number Theory - Chinese Remainder Theorem (CRT)
# Solves x = a_i (mod m_i) for pairwise coprime moduli, and shows how CRT
# speeds up arithmetic (e.g. RSA decryption) by working modulo the factors.
# Run: python3 crypto_chinese_remainder_theorem.py

from math import gcd, prod


def crt(remainders, moduli, trace=False):
    for i in range(len(moduli)):
        for j in range(i + 1, len(moduli)):
            if gcd(moduli[i], moduli[j]) != 1:
                raise ValueError("moduli must be pairwise coprime")
    M = prod(moduli)
    x = 0
    for a, m in zip(remainders, moduli):
        Mi = M // m
        yi = pow(Mi, -1, m)               # inverse of Mi modulo m
        if trace:
            print(f"   a={a}, m={m}, M_i={Mi}, M_i^-1 mod m={yi}, term={a * Mi * yi}")
        x += a * Mi * yi
    return x % M, M


def main():
    rem, mod = [2, 3, 2], [3, 5, 7]
    print("Sun Tzu's puzzle: x = 2 (mod 3), x = 3 (mod 5), x = 2 (mod 7)")
    x, M = crt(rem, mod, trace=True)
    print(f"   x = {x} (mod {M})")

    print("\nRepresenting numbers by residues mod (37, 49):")
    m = [37, 49]
    a, b = 973, 678
    ra = [a % k for k in m]
    rb = [b % k for k in m]
    sum_r = [(x + y) % k for x, y, k in zip(ra, rb, m)]
    prod_r = [(x * y) % k for x, y, k in zip(ra, rb, m)]
    print(f"   {a} -> {ra}, {b} -> {rb}")
    print(f"   sum residues {sum_r} -> {crt(sum_r, m)[0]}  (true {(a + b) % 1813})")
    print(f"   product residues {prod_r} -> {crt(prod_r, m)[0]}  (true {(a * b) % 1813})")

    print("\nRSA decryption with CRT (p=17, q=11, d=23, c=11):")
    p, q, d, c = 17, 11, 23, 11
    mp = pow(c, d % (p - 1), p)
    mq = pow(c, d % (q - 1), q)
    m_val, _ = crt([mp, mq], [p, q])
    print(f"   m mod p = {mp}, m mod q = {mq}, combined m = {m_val}, direct = {pow(c, d, p * q)}")


if __name__ == "__main__":
    main()
