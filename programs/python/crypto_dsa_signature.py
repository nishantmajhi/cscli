# Course: CSC327 Cryptography
# Unit 4: Digital Signature Standard - Digital Signature Algorithm (DSA)
# Generates domain parameters (p, q, g), keys x and y = g^x mod p, signs
# with r = (g^k mod p) mod q, s = k^-1 (H(m) + x r) mod q and verifies.
# Uses a small 160-bit q / 512-bit p so the run is quick.
# Run: python3 crypto_dsa_signature.py

import hashlib
import random


def is_prime(n, rng, rounds=30):
    if n < 4:
        return n in (2, 3)
    if n % 2 == 0:
        return False
    d, s = n - 1, 0
    while d % 2 == 0:
        d, s = d // 2, s + 1
    for _ in range(rounds):
        x = pow(rng.randrange(2, n - 1), d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def generate_params(rng, qbits=160, pbits=512):
    while True:
        q = rng.getrandbits(qbits) | (1 << (qbits - 1)) | 1
        if is_prime(q, rng):
            break
    while True:
        # choose p = k*q + 1 of the right size so that q divides p - 1
        k = rng.getrandbits(pbits - qbits) | (1 << (pbits - qbits - 1))
        p = k * q + 1
        if is_prime(p, rng):
            break
    h = 2
    while True:
        g = pow(h, (p - 1) // q, p)          # element of order q
        if g > 1:
            return p, q, g
        h += 1


def H(m, q):
    return int.from_bytes(hashlib.sha1(m).digest(), "big") % q


def sign(m, p, q, g, x, rng):
    while True:
        k = rng.randrange(1, q)              # fresh secret per signature!
        r = pow(g, k, p) % q
        s = pow(k, -1, q) * (H(m, q) + x * r) % q
        if r and s:
            return r, s


def verify(m, r, s, p, q, g, y):
    if not (0 < r < q and 0 < s < q):
        return False
    w = pow(s, -1, q)
    u1, u2 = H(m, q) * w % q, r * w % q
    v = pow(g, u1, p) * pow(y, u2, p) % p % q
    return v == r


def main():
    rng = random.Random(11)
    p, q, g = generate_params(rng)
    x = rng.randrange(1, q)
    y = pow(g, x, p)
    print("p =", hex(p)[:42] + "...", f"({p.bit_length()} bits)")
    print("q =", hex(q), f"({q.bit_length()} bits)")
    print("g =", hex(g)[:42] + "...")
    print("private x =", hex(x)[:20] + "...", " public y =", hex(y)[:20] + "...")
    m = b"Contract: deliver 10 laptops"
    r, s = sign(m, p, q, g, x, rng)
    print("\nMessage  :", m)
    print("Signature: r =", hex(r), "\n           s =", hex(s))
    print("Verify    :", verify(m, r, s, p, q, g, y))
    print("Tampered  :", verify(b"Contract: deliver 99 laptops", r, s, p, q, g, y))

    print("\nWhy k must never repeat: two signatures with the same k leak x")
    k = rng.randrange(1, q)
    m1, m2 = b"msg one", b"msg two"
    r1 = pow(g, k, p) % q
    s1 = pow(k, -1, q) * (H(m1, q) + x * r1) % q
    s2 = pow(k, -1, q) * (H(m2, q) + x * r1) % q
    k_rec = (H(m1, q) - H(m2, q)) * pow(s1 - s2, -1, q) % q
    x_rec = (s1 * k_rec - H(m1, q)) * pow(r1, -1, q) % q
    print("   recovered private key equals x:", x_rec == x)


if __name__ == "__main__":
    main()
