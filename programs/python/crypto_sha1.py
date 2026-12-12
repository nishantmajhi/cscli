# Course: CSC327 Cryptography
# Unit 4: Secure Hash Algorithms - SHA-1
# SHA-1 from FIPS 180: big-endian padding, message schedule of 80 words
# (W[t] = rotl1(W[t-3]^W[t-8]^W[t-14]^W[t-16])) and 80 steps in four stages.
# Every digest is compared with hashlib.sha1.
# Run: python3 crypto_sha1.py

import hashlib

MASK = 0xFFFFFFFF


def rotl(x, n):
    return ((x << n) | (x >> (32 - n))) & MASK


def sha1(message):
    msg = bytearray(message)
    bit_len = 8 * len(message)
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    msg += bit_len.to_bytes(8, "big")

    h = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0]
    for off in range(0, len(msg), 64):
        w = [int.from_bytes(msg[off + 4 * t: off + 4 * t + 4], "big") for t in range(16)]
        for t in range(16, 80):
            w.append(rotl(w[t - 3] ^ w[t - 8] ^ w[t - 14] ^ w[t - 16], 1))
        a, b, c, d, e = h
        for t in range(80):
            if t < 20:
                f, k = (b & c) | (~b & d), 0x5A827999
            elif t < 40:
                f, k = b ^ c ^ d, 0x6ED9EBA1
            elif t < 60:
                f, k = (b & c) | (b & d) | (c & d), 0x8F1BBCDC
            else:
                f, k = b ^ c ^ d, 0xCA62C1D6
            temp = (rotl(a, 5) + (f & MASK) + e + k + w[t]) & MASK
            a, b, c, d, e = temp, a, rotl(b, 30), c, d
        h = [(x + y) & MASK for x, y in zip(h, (a, b, c, d, e))]
    return "".join(f"{x:08x}" for x in h)


def main():
    tests = [b"", b"abc", b"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
             b"The quick brown fox jumps over the lazy dog", b"a" * 1000]
    for t in tests:
        mine, ref = sha1(t), hashlib.sha1(t).hexdigest()
        label = t if len(t) < 45 else t[:20] + b"..."
        print(f"SHA1({label!r}) = {mine}  {'OK' if mine == ref else 'MISMATCH'}")
    print("\nSHA-1 output is 160 bits; collisions were found in 2017 (SHAttered).")


if __name__ == "__main__":
    main()
