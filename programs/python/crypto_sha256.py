# Course: CSC327 Cryptography
# Unit 4: Secure Hash Algorithms - SHA-2 (SHA-256)
# SHA-256 from FIPS 180-4: constants from cube roots of primes, the
# sigma functions, Ch/Maj and 64 rounds. Compared with hashlib.sha256.
# Run: python3 crypto_sha256.py

import hashlib
from math import isqrt

MASK = 0xFFFFFFFF


def first_primes(n):
    primes, k = [], 2
    while len(primes) < n:
        if all(k % p for p in primes):
            primes.append(k)
        k += 1
    return primes


def icbrt_frac(p):
    """First 32 bits of the fractional part of cbrt(p), using exact integers."""
    target = p << 96
    lo, hi = 0, 1 << 40
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if mid ** 3 <= target:
            lo = mid
        else:
            hi = mid - 1
    return lo & MASK


def isqrt_frac(p):
    """First 32 bits of the fractional part of sqrt(p)."""
    return isqrt(p << 64) & MASK


PRIMES = first_primes(64)
K = [icbrt_frac(p) for p in PRIMES]
H0 = [isqrt_frac(p) for p in PRIMES[:8]]


def rotr(x, n):
    return ((x >> n) | (x << (32 - n))) & MASK


def sha256(message):
    msg = bytearray(message)
    bit_len = 8 * len(message)
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    msg += bit_len.to_bytes(8, "big")
    h = list(H0)
    for off in range(0, len(msg), 64):
        w = [int.from_bytes(msg[off + 4 * t: off + 4 * t + 4], "big") for t in range(16)]
        for t in range(16, 64):
            s0 = rotr(w[t - 15], 7) ^ rotr(w[t - 15], 18) ^ (w[t - 15] >> 3)
            s1 = rotr(w[t - 2], 17) ^ rotr(w[t - 2], 19) ^ (w[t - 2] >> 10)
            w.append((w[t - 16] + s0 + w[t - 7] + s1) & MASK)
        a, b, c, d, e, f, g, hh = h
        for t in range(64):
            S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
            ch = (e & f) ^ (~e & g)
            t1 = (hh + S1 + ch + K[t] + w[t]) & MASK
            S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
            maj = (a & b) ^ (a & c) ^ (b & c)
            t2 = (S0 + maj) & MASK
            a, b, c, d, e, f, g, hh = (t1 + t2) & MASK, a, b, c, (d + t1) & MASK, e, f, g
        h = [(x + y) & MASK for x, y in zip(h, (a, b, c, d, e, f, g, hh))]
    return "".join(f"{x:08x}" for x in h)


def main():
    print("K[0..3] =", [hex(k) for k in K[:4]], "(should start 0x428a2f98)")
    print("H0[0]   =", hex(H0[0]), "(should be 0x6a09e667)\n")
    for t in [b"", b"abc", b"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq", b"z" * 777]:
        mine, ref = sha256(t), hashlib.sha256(t).hexdigest()
        label = t if len(t) < 30 else t[:20] + b"..."
        print(f"SHA256({label!r})\n   = {mine}  {'OK' if mine == ref else 'MISMATCH'}")


if __name__ == "__main__":
    main()
