# Course: CSC327 Cryptography
# Unit 3: Asymmetric Ciphers - ElGamal cryptosystem (and ElGamal signature)
# Keys: q prime, alpha primitive root, private XA, public YA = alpha^XA.
# Encryption C1 = alpha^k, C2 = K*M with K = YA^k; decryption M = C2*K^-1.
# Run: python3 crypto_elgamal.py

import random
from math import gcd


def encrypt(m, q, alpha, ya, k):
    K = pow(ya, k, q)                  # one-time key
    return pow(alpha, k, q), K * m % q


def decrypt(c1, c2, q, xa):
    K = pow(c1, xa, q)
    return c2 * pow(K, -1, q) % q


def sign(m, q, alpha, xa, k):
    s1 = pow(alpha, k, q)
    s2 = pow(k, -1, q - 1) * (m - xa * s1) % (q - 1)
    return s1, s2


def verify(m, s1, s2, q, alpha, ya):
    return pow(alpha, m, q) == pow(ya, s1, q) * pow(s1, s2, q) % q


def main():
    q, alpha = 19, 10
    xa = 5
    ya = pow(alpha, xa, q)
    print(f"Stallings example: q={q}, alpha={alpha}, XA={xa}, YA={ya}")
    m, k = 17, 6
    c1, c2 = encrypt(m, q, alpha, ya, k)
    print(f"  encrypt M={m} with k={k}: (C1, C2) = ({c1}, {c2})  (expected (11, 5))")
    print(f"  decrypt: M = {decrypt(c1, c2, q, xa)}")

    s1, s2 = sign(14, q, alpha, 16, 5)
    ya16 = pow(alpha, 16, q)
    print(f"\nSignature of m=14 (XA=16, K=5): (S1, S2) = ({s1}, {s2})  (expected (3, 4))")
    print("  valid?", verify(14, s1, s2, q, alpha, ya16), "| tampered m=15 valid?",
          verify(15, s1, s2, q, alpha, ya16))

    rng = random.Random(1)
    q = 2 ** 127 - 1                   # a Mersenne prime
    alpha = 3
    xa = rng.randrange(2, q - 1)
    ya = pow(alpha, xa, q)
    msg = int.from_bytes(b"Hello ElGamal", "big")
    k = rng.randrange(2, q - 1)
    while gcd(k, q - 1) != 1:
        k = rng.randrange(2, q - 1)
    c1, c2 = encrypt(msg, q, alpha, ya, k)
    back = decrypt(c1, c2, q, xa)
    print(f"\n127-bit prime: decrypted text = {back.to_bytes(13, 'big')}")
    print("The same plaintext encrypts differently with each random k (probabilistic).")


if __name__ == "__main__":
    main()
