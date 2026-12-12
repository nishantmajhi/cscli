# Course: CSC327 Cryptography
# Unit 4: Cryptographic Hash Functions - MD5 message digest
# MD5 written from RFC 1321: padding, 512-bit blocks, four rounds of 16
# steps with functions F, G, H, I and constants T[i] = floor(2^32 |sin i|).
# Each result is compared with hashlib.md5.
# Run: python3 crypto_md5.py

import hashlib
import math

S = [7, 12, 17, 22] * 4 + [5, 9, 14, 20] * 4 + [4, 11, 16, 23] * 4 + [6, 10, 15, 21] * 4
T = [int(abs(math.sin(i + 1)) * 2 ** 32) & 0xFFFFFFFF for i in range(64)]
MASK = 0xFFFFFFFF


def rotl(x, n):
    return ((x << n) | (x >> (32 - n))) & MASK


def md5(message):
    msg = bytearray(message)
    bit_len = (8 * len(msg)) & 0xFFFFFFFFFFFFFFFF
    msg.append(0x80)                                   # a single 1 bit
    while len(msg) % 64 != 56:
        msg.append(0)                                  # then zeros
    msg += bit_len.to_bytes(8, "little")               # 64-bit length, little-endian

    a0, b0, c0, d0 = 0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476
    for off in range(0, len(msg), 64):
        X = [int.from_bytes(msg[off + 4 * j: off + 4 * j + 4], "little") for j in range(16)]
        a, b, c, d = a0, b0, c0, d0
        for i in range(64):
            if i < 16:
                f, g = (b & c) | (~b & d), i                   # round 1: F
            elif i < 32:
                f, g = (b & d) | (c & ~d), (5 * i + 1) % 16    # round 2: G
            elif i < 48:
                f, g = b ^ c ^ d, (3 * i + 5) % 16             # round 3: H
            else:
                f, g = c ^ (b | ~d), (7 * i) % 16              # round 4: I
            f &= MASK
            a, d, c, b = d, c, b, (b + rotl((a + f + T[i] + X[g]) & MASK, S[i])) & MASK
        a0, b0 = (a0 + a) & MASK, (b0 + b) & MASK
        c0, d0 = (c0 + c) & MASK, (d0 + d) & MASK
    return b"".join(x.to_bytes(4, "little") for x in (a0, b0, c0, d0)).hex()


def main():
    tests = [b"", b"a", b"abc", b"message digest", b"abcdefghijklmnopqrstuvwxyz",
             b"The quick brown fox jumps over the lazy dog", b"x" * 1000]
    for t in tests:
        mine, ref = md5(t), hashlib.md5(t).hexdigest()
        label = t if len(t) < 50 else t[:20] + b"..."
        print(f"MD5({label!r}) = {mine}  {'OK' if mine == ref else 'MISMATCH ' + ref}")
    print("\nNote: MD5 is broken (practical collisions); use SHA-256 today.")


if __name__ == "__main__":
    main()
