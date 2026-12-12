# Course: CSC327 Cryptography
# Unit 4: Hash Functions - Properties of hash functions (avalanche effect)
# Flipping one input bit changes about half of the output bits of a good
# hash. Compares MD5, SHA-1 and SHA-256 with a weak checksum.
# Run: python3 crypto_avalanche_effect.py

import hashlib
import random


def bit_diff(a, b):
    return sum(bin(x ^ y).count("1") for x, y in zip(a, b))


def weak_checksum(data):
    """Sum of bytes mod 2^16: NOT a cryptographic hash."""
    return (sum(data) % 65536).to_bytes(2, "big")


def main():
    msg = b"The quick brown fox jumps over the lazy dog"
    flipped = bytearray(msg)
    flipped[0] ^= 0x01                         # change 'T' to 'U'
    flipped = bytes(flipped)
    print("m1 =", msg)
    print("m2 =", flipped, "(one bit different)\n")
    for name in ("md5", "sha1", "sha256"):
        h1 = hashlib.new(name, msg).digest()
        h2 = hashlib.new(name, flipped).digest()
        bits = len(h1) * 8
        d = bit_diff(h1, h2)
        print(f"{name:7}: {h1.hex()[:32]}...")
        print(f"{'':7}  {h2.hex()[:32]}...  {d}/{bits} bits differ ({100 * d / bits:.1f}%)")

    c1, c2 = weak_checksum(msg), weak_checksum(flipped)
    print(f"checksum: {c1.hex()} vs {c2.hex()}  only {bit_diff(c1, c2)}/16 bits differ")

    rng = random.Random(3)
    total, trials = 0, 1000
    for _ in range(trials):
        m = bytes(rng.randrange(256) for _ in range(32))
        i = rng.randrange(256)
        m2 = bytearray(m)
        m2[i // 8] ^= 1 << (i % 8)
        total += bit_diff(hashlib.sha256(m).digest(), hashlib.sha256(bytes(m2)).digest())
    print(f"\nSHA-256 average over {trials} random one-bit flips: {total / trials:.1f} of 256 bits")


if __name__ == "__main__":
    main()
