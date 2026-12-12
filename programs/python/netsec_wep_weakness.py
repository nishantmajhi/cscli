# Course: CSC416 Network Security
# Unit 4: Wireless security - why WEP is broken
# WEP encrypts frame || CRC-32 with RC4(IV || key) and a 24-bit IV.
# Demonstrates (1) keystream reuse when an IV repeats (XOR of two
# ciphertexts = XOR of plaintexts), (2) the bit-flipping attack that keeps
# the CRC-32 "integrity" check valid, and (3) the IV birthday problem.
# Run: python3 netsec_wep_weakness.py

import math
import zlib

KEY = b"\x1f\x2e\x3d\x4c\x5b"                  # 40-bit WEP key


def rc4(key, n):
    S = list(range(256))
    j = 0
    for i in range(256):                         # key scheduling
        j = (j + S[i] + key[i % len(key)]) % 256
        S[i], S[j] = S[j], S[i]
    i = j = 0
    out = bytearray()
    for _ in range(n):                           # keystream generation
        i = (i + 1) % 256
        j = (j + S[i]) % 256
        S[i], S[j] = S[j], S[i]
        out.append(S[(S[i] + S[j]) % 256])
    return bytes(out)


def xor(a, b):
    return bytes(x ^ y for x, y in zip(a, b))


def wep_encrypt(iv, plaintext):
    icv = zlib.crc32(plaintext).to_bytes(4, "little")
    data = plaintext + icv
    return iv, xor(data, rc4(iv + KEY, len(data)))


def wep_decrypt(iv, ct):
    data = xor(ct, rc4(iv + KEY, len(ct)))
    pt, icv = data[:-4], data[-4:]
    return pt, zlib.crc32(pt).to_bytes(4, "little") == icv


if __name__ == "__main__":
    print("RC4 test (key 'Key', plaintext 'Plaintext'):",
          xor(b"Plaintext", rc4(b"Key", 9)).hex(), "(expected bbf316e8d940af0ad3)")
    iv = b"\x00\x00\x07"
    p1, p2 = b"PAY Rs 100 TO RAM", b"LOGIN admin:12345"
    _, c1 = wep_encrypt(iv, p1)
    _, c2 = wep_encrypt(iv, p2)
    print("\n1) Two frames with the same IV:")
    x = xor(c1, c2)
    print("   C1 xor C2 == P1 xor P2:", x[:len(p1)] == xor(p1, p2))
    print("   knowing P1 reveals P2 :", xor(x[:len(p1)], p1))

    print("\n2) Bit-flipping with CRC-32 linearity (attacker does not know the key):")
    target = xor(b"PAY Rs 100 TO RAM", b"PAY Rs 900 TO RAM")          # wanted change
    delta = target + zlib.crc32(target).to_bytes(4, "little")
    zero = zlib.crc32(bytes(len(target))).to_bytes(4, "little")
    delta = target + xor(delta[-4:], zero)        # crc(a^b) = crc(a)^crc(b)^crc(0)
    forged = xor(c1, delta)
    pt, ok = wep_decrypt(iv, forged)
    print(f"   receiver decrypts: {pt}  ICV valid: {ok}")

    print("\n3) IV space is only 2^24: chance of a repeated IV after n frames")
    for n in (1000, 5000, 10000, 50000):
        p = 1 - math.exp(-n * (n - 1) / (2 * 2 ** 24))
        print(f"   {n:6} frames: {p:.1%}")
    print("WPA2 replaces this with AES-CCMP (strong MIC, 48-bit packet numbers).")
