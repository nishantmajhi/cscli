# Course: CSC327 Cryptography
# Unit 4: Secure Hash Algorithms - SHA-2 (SHA-512, as described by Stallings)
# 1024-bit blocks, 64-bit words, 80 rounds. Round constants are derived
# from cube roots of the first 80 primes. Compared with hashlib.
# Run: python3 crypto_sha512.py

import hashlib

MASK = (1 << 64) - 1


def first_primes(n):
    primes, k = [], 2
    while len(primes) < n:
        if all(k % p for p in primes if p * p <= k):
            primes.append(k)
        k += 1
    return primes


def iroot(n, k):
    """Integer k-th root (floor) by Newton's method."""
    x = 1 << ((n.bit_length() + k - 1) // k)
    while True:
        y = ((k - 1) * x + n // x ** (k - 1)) // k
        if y >= x:
            return x
        x = y


def frac_bits(p, k):
    """First 64 bits of the fractional part of p^(1/k)."""
    return iroot(p << (64 * k), k) & MASK


PRIMES = first_primes(80)
K = [frac_bits(p, 3) for p in PRIMES]          # 80 round constants
H0 = [frac_bits(p, 2) for p in PRIMES[:8]]     # initial hash value


def rotr(x, n):
    return ((x >> n) | (x << (64 - n))) & MASK


def sha512(message):
    # Padding: 1 bit, zeros, then the 128-bit length, to a multiple of 1024 bits.
    ml = len(message) * 8
    message += b"\x80" + b"\x00" * ((112 - (len(message) + 1)) % 128) + ml.to_bytes(16, "big")
    h = H0[:]
    for off in range(0, len(message), 128):
        w = [int.from_bytes(message[off + 8 * i: off + 8 * i + 8], "big") for i in range(16)]
        for t in range(16, 80):                 # message schedule
            s0 = rotr(w[t - 15], 1) ^ rotr(w[t - 15], 8) ^ (w[t - 15] >> 7)
            s1 = rotr(w[t - 2], 19) ^ rotr(w[t - 2], 61) ^ (w[t - 2] >> 6)
            w.append((w[t - 16] + s0 + w[t - 7] + s1) & MASK)
        a, b, c, d, e, f, g, hh = h
        for t in range(80):                     # 80 rounds
            ch = (e & f) ^ (~e & g)
            maj = (a & b) ^ (a & c) ^ (b & c)
            t1 = (hh + (rotr(e, 14) ^ rotr(e, 18) ^ rotr(e, 41)) + ch + K[t] + w[t]) & MASK
            t2 = ((rotr(a, 28) ^ rotr(a, 34) ^ rotr(a, 39)) + maj) & MASK
            a, b, c, d, e, f, g, hh = (t1 + t2) & MASK, a, b, c, (d + t1) & MASK, e, f, g
        h = [(x + y) & MASK for x, y in zip(h, (a, b, c, d, e, f, g, hh))]
    return b"".join(x.to_bytes(8, "big") for x in h).hex()


def main():
    print(f"K[0] = {K[0]:016x} (standard: 428a2f98d728ae22)")
    print(f"H0[0]= {H0[0]:016x} (standard: 6a09e667f3bcc908)\n")
    for msg in (b"", b"abc", b"abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmn"
                b"hijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu", b"z" * 300):
        mine = sha512(msg)
        ok = "OK" if mine == hashlib.sha512(msg).hexdigest() else "MISMATCH"
        shown = msg if len(msg) <= 20 else msg[:20] + b"..."
        print(f"SHA512({shown!r})\n   = {mine[:64]}\n     {mine[64:]}  {ok}")


if __name__ == "__main__":
    main()
