# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Modes of operation (ECB, CBC, CFB, OFB, CTR)
# Uses a compact AES-128 as the block cipher and checks every mode against
# the NIST SP 800-38A test vectors; also shows PKCS#7 padding and why ECB
# leaks patterns.
# Run: python3 crypto_block_cipher_modes.py


def xtime(a):
    a <<= 1
    return a ^ 0x11B if a & 0x100 else a


def gmul(a, b):
    r = 0
    while b:
        if b & 1:
            r ^= a
        a, b = xtime(a), b >> 1
    return r


def _sbox():
    box = []
    for x in range(256):
        inv = next((y for y in range(1, 256) if gmul(x, y) == 1), 0) if x else 0
        s = inv
        for i in range(1, 5):
            s ^= ((inv << i) | (inv >> (8 - i))) & 0xFF
        box.append(s ^ 0x63)
    return box


SBOX = _sbox()
INV_SBOX = [SBOX.index(i) for i in range(256)]


class AES128:
    def __init__(self, key):
        w = [list(key[i:i + 4]) for i in range(0, 16, 4)]
        rcon = 1
        for i in range(4, 44):
            t = list(w[-1])
            if i % 4 == 0:
                t = [SBOX[b] for b in t[1:] + t[:1]]
                t[0] ^= rcon
                rcon = xtime(rcon)
            w.append([a ^ b for a, b in zip(w[i - 4], t)])
        self.rk = [sum(w[4 * r:4 * r + 4], []) for r in range(11)]

    @staticmethod
    def _shift(s, d):
        return [s[r + 4 * ((c + d * r) % 4)] for c in range(4) for r in range(4)]

    @staticmethod
    def _mix(s, m):
        return [gmul(m[0], s[4*c+r]) ^ gmul(m[1], s[4*c+(r+1) % 4]) ^
                gmul(m[2], s[4*c+(r+2) % 4]) ^ gmul(m[3], s[4*c+(r+3) % 4])
                for c in range(4) for r in range(4)]

    def encrypt(self, block):
        s = [a ^ b for a, b in zip(block, self.rk[0])]
        for rnd in range(1, 11):
            s = self._shift([SBOX[b] for b in s], 1)
            if rnd < 10:
                s = self._mix(s, (2, 3, 1, 1))
            s = [a ^ b for a, b in zip(s, self.rk[rnd])]
        return bytes(s)

    def decrypt(self, block):
        s = [a ^ b for a, b in zip(block, self.rk[10])]
        for rnd in range(9, -1, -1):
            s = [INV_SBOX[b] for b in self._shift(s, -1)]
            s = [a ^ b for a, b in zip(s, self.rk[rnd])]
            if rnd:
                s = self._mix(s, (14, 11, 13, 9))
        return bytes(s)


def xor(a, b):
    return bytes(x ^ y for x, y in zip(a, b))


def blocks(data):
    return [data[i:i + 16] for i in range(0, len(data), 16)]


def pkcs7_pad(data):
    n = 16 - len(data) % 16
    return data + bytes([n]) * n


def pkcs7_unpad(data):
    return data[:-data[-1]]


def ecb_encrypt(c, data):
    return b"".join(c.encrypt(b) for b in blocks(data))


def ecb_decrypt(c, data):
    return b"".join(c.decrypt(b) for b in blocks(data))


def cbc_encrypt(c, data, iv):
    out, prev = [], iv
    for b in blocks(data):
        prev = c.encrypt(xor(b, prev))     # chain: C_i = E(P_i xor C_{i-1})
        out.append(prev)
    return b"".join(out)


def cbc_decrypt(c, data, iv):
    out, prev = [], iv
    for b in blocks(data):
        out.append(xor(c.decrypt(b), prev))
        prev = b
    return b"".join(out)


def cfb_encrypt(c, data, iv):
    out, reg = [], iv
    for b in blocks(data):
        reg = xor(b, c.encrypt(reg))       # C_i = P_i xor E(C_{i-1})
        out.append(reg)
    return b"".join(out)


def cfb_decrypt(c, data, iv):
    out, reg = [], iv
    for b in blocks(data):
        out.append(xor(b, c.encrypt(reg)))
        reg = b
    return b"".join(out)


def ofb(c, data, iv):                      # same function encrypts and decrypts
    out, reg = [], iv
    for b in blocks(data):
        reg = c.encrypt(reg)               # keystream independent of data
        out.append(xor(b, reg))
    return b"".join(out)


def ctr(c, data, counter):
    out, n = [], int.from_bytes(counter, "big")
    for b in blocks(data):
        ks = c.encrypt(n.to_bytes(16, "big"))
        out.append(xor(b, ks))
        n = (n + 1) % (1 << 128)
    return b"".join(out)


def main():
    key = bytes.fromhex("2b7e151628aed2a6abf7158809cf4f3c")
    pt = bytes.fromhex("6bc1bee22e409f96e93d7e117393172a"
                       "ae2d8a571e03ac9c9eb76fac45af8e51")
    iv = bytes(range(16))
    ctr0 = bytes.fromhex("f0f1f2f3f4f5f6f7f8f9fafbfcfdfeff")
    aes = AES128(key)
    expected = {
        "ECB": "3ad77bb40d7a3660a89ecaf32466ef97f5d3d58503b9699de785895a96fdbaaf",
        "CBC": "7649abac8119b246cee98e9b12e9197d5086cb9b507219ee95db113a917678b2",
        "CFB": "3b3fd92eb72dad20333449f8e83cfb4ac8a64537a0b3a93fcde3cdad9f1ce58b",
        "OFB": "3b3fd92eb72dad20333449f8e83cfb4a7789508d16918f03f53c52dac54ed825",
        "CTR": "874d6191b620e3261bef6864990db6ce9806f66b7970fdff8617187bb9fffdff",
    }
    results = {
        "ECB": (ecb_encrypt(aes, pt), lambda c: ecb_decrypt(aes, c)),
        "CBC": (cbc_encrypt(aes, pt, iv), lambda c: cbc_decrypt(aes, c, iv)),
        "CFB": (cfb_encrypt(aes, pt, iv), lambda c: cfb_decrypt(aes, c, iv)),
        "OFB": (ofb(aes, pt, iv), lambda c: ofb(aes, c, iv)),
        "CTR": (ctr(aes, pt, ctr0), lambda c: ctr(aes, c, ctr0)),
    }
    print("NIST SP 800-38A, AES-128, two blocks")
    for mode, (ct, dec) in results.items():
        ok = ct.hex() == expected[mode]
        print(f"  {mode}: {ct.hex()}  {'OK' if ok else 'MISMATCH'}"
              f"  round-trip {'OK' if dec(ct) == pt else 'FAIL'}")

    print("\nPKCS#7 padding of a 21-byte message:")
    msg = b"Attack at dawn, Sir!!"
    padded = pkcs7_pad(msg)
    print("  padded:", padded)
    c = cbc_encrypt(aes, padded, iv)
    print("  CBC   :", c.hex())
    print("  back  :", pkcs7_unpad(cbc_decrypt(aes, c, iv)))

    print("\nECB leaks patterns: two equal plaintext blocks")
    same = b"YELLOW SUBMARINE" * 2
    print("  ECB:", [b.hex()[:12] for b in blocks(ecb_encrypt(aes, same))])
    print("  CBC:", [b.hex()[:12] for b in blocks(cbc_encrypt(aes, same, iv))])


if __name__ == "__main__":
    main()
