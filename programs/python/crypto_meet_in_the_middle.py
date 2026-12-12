# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Double DES and the meet-in-the-middle attack
# Uses a tiny 8-bit-key toy cipher so the attack runs instantly: double
# encryption with two keys costs about 2 * 2^k work to break, not 2^(2k).
# Run: python3 crypto_meet_in_the_middle.py

SBOX = [0xE, 0x4, 0xD, 0x1, 0x2, 0xF, 0xB, 0x8, 0x3, 0xA, 0x6, 0xC, 0x5, 0x9, 0x0, 0x7]
INV = [SBOX.index(i) for i in range(16)]


def sub(x, box):
    return sum(box[(x >> s) & 0xF] << s for s in (0, 4, 8, 12))


def rot(x, n):
    return ((x << n) | (x >> (16 - n))) & 0xFFFF


def enc(x, k):                     # toy 16-bit block cipher, 8-bit key
    kk = k | (k << 8)
    for r in range(4):
        x = rot(sub(x ^ kk, SBOX), 5)
        kk = rot(kk, 3)
    return x ^ kk


def dec(y, k):
    keys = []
    kk = k | (k << 8)
    for r in range(4):
        keys.append(kk)
        kk = rot(kk, 3)
    y ^= kk
    for kk in reversed(keys):
        y = sub(rot(y, 11), INV) ^ kk
    return y


def main():
    k1, k2 = 0x3C, 0xA7
    pairs = [(p, enc(enc(p, k1), k2)) for p in (0x1234, 0xBEEF, 0x0F0F)]
    print("Secret keys k1=%02X k2=%02X (attacker does not know them)" % (k1, k2))
    for p, c in pairs:
        print(f"  known pair P={p:04X} C={c:04X}")

    p0, c0 = pairs[0]
    table = {}
    for a in range(256):                       # forward: E(k1, P) for every k1
        table.setdefault(enc(p0, a), []).append(a)
    candidates = []
    for b in range(256):                       # backward: D(k2, C) for every k2
        mid = dec(c0, b)
        for a in table.get(mid, []):
            candidates.append((a, b))
    print(f"\nWork: 256 encryptions + 256 decryptions (instead of 65536 trials)")
    print(f"Candidates matching first pair: {len(candidates)}")
    good = [(a, b) for a, b in candidates
            if all(enc(enc(p, a), b) == c for p, c in pairs[1:])]
    print("Candidates surviving other pairs:", [f"({a:02X},{b:02X})" for a, b in good])


if __name__ == "__main__":
    main()
