# Course: CSC327 Cryptography
# Unit 4: Cryptographic Hash Functions - MD4 message digest
# MD4 from RFC 1320: three rounds of 16 operations with functions F, G, H.
# hashlib often lacks MD4, so results are checked against the RFC test suite.
# Run: python3 crypto_md4.py

MASK = 0xFFFFFFFF


def rotl(x, n):
    return ((x << n) | (x >> (32 - n))) & MASK


def md4(message):
    msg = bytearray(message)
    bit_len = 8 * len(message)
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    msg += (bit_len & 0xFFFFFFFFFFFFFFFF).to_bytes(8, "little")

    h = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476]
    F = lambda x, y, z: (x & y) | (~x & z)
    G = lambda x, y, z: (x & y) | (x & z) | (y & z)
    H = lambda x, y, z: x ^ y ^ z
    for off in range(0, len(msg), 64):
        X = [int.from_bytes(msg[off + 4 * j: off + 4 * j + 4], "little") for j in range(16)]
        a, b, c, d = h
        # round 1
        for i in range(16):
            s = [3, 7, 11, 19][i % 4]
            a = rotl((a + F(b, c, d) + X[i]) & MASK, s)
            a, b, c, d = d, a, b, c
        # round 2: words in order 0,4,8,12,1,5,...; constant sqrt(2)
        for i in range(16):
            k = (i % 4) * 4 + i // 4
            s = [3, 5, 9, 13][i % 4]
            a = rotl((a + G(b, c, d) + X[k] + 0x5A827999) & MASK, s)
            a, b, c, d = d, a, b, c
        # round 3: words in bit-reversed order; constant sqrt(3)
        order = [0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15]
        for i in range(16):
            s = [3, 9, 11, 15][i % 4]
            a = rotl((a + H(b, c, d) + X[order[i]] + 0x6ED9EBA1) & MASK, s)
            a, b, c, d = d, a, b, c
        h = [(x + y) & MASK for x, y in zip(h, (a, b, c, d))]
    return b"".join(x.to_bytes(4, "little") for x in h).hex()


def main():
    rfc = [(b"", "31d6cfe0d16ae931b73c59d7e0c089c0"),
           (b"a", "bde52cb31de33e46245e05fbdbd6fb24"),
           (b"abc", "a448017aaf21d8525fc10ae87aa6729d"),
           (b"message digest", "d9130a8164549fe818874806e1c7014b"),
           (b"abcdefghijklmnopqrstuvwxyz", "d79e1c308aa5bbcdeea8ed63df412da9"),
           (b"1234567890" * 8, "e33b4ddc9c38f2199c3e7b164fcc0536")]
    for msg, expected in rfc:
        got = md4(msg)
        label = msg if len(msg) < 30 else msg[:20] + b"..."
        print(f"MD4({label!r}) = {got}  {'OK' if got == expected else 'expected ' + expected}")


if __name__ == "__main__":
    main()
