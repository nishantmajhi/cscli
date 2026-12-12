# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Advanced Encryption Standard (AES-128)
# Full AES-128 encryption and decryption. The S-box is computed from the
# GF(2^8) multiplicative inverse plus the affine transform; the cipher uses
# SubBytes, ShiftRows, MixColumns, AddRoundKey and the key expansion.
# Verified against the FIPS-197 test vectors.
# Run: python3 crypto_aes128.py


def xtime(a):
    """Multiply by x (i.e. 2) in GF(2^8) modulo x^8 + x^4 + x^3 + x + 1."""
    a <<= 1
    return (a ^ 0x11B) if a & 0x100 else a


def gmul(a, b):
    result = 0
    while b:
        if b & 1:
            result ^= a
        a = xtime(a)
        b >>= 1
    return result


def build_sbox():
    sbox = [0] * 256
    for x in range(256):
        inv = 0
        if x:
            inv = next(y for y in range(1, 256) if gmul(x, y) == 1)
        # affine transform: b ^ rotl(b,1) ^ rotl(b,2) ^ rotl(b,3) ^ rotl(b,4) ^ 0x63
        s = inv
        for i in range(1, 5):
            s ^= ((inv << i) | (inv >> (8 - i))) & 0xFF
        sbox[x] = s ^ 0x63
    return sbox


SBOX = build_sbox()
INV_SBOX = [SBOX.index(i) for i in range(256)]


def key_expansion(key):
    """16-byte key -> 44 words (11 round keys of 16 bytes)."""
    w = [list(key[4 * i:4 * i + 4]) for i in range(4)]
    rcon = 1
    for i in range(4, 44):
        temp = list(w[i - 1])
        if i % 4 == 0:
            temp = temp[1:] + temp[:1]                 # RotWord
            temp = [SBOX[b] for b in temp]             # SubWord
            temp[0] ^= rcon
            rcon = xtime(rcon)
        w.append([a ^ b for a, b in zip(w[i - 4], temp)])
    return [sum(w[4 * r:4 * r + 4], []) for r in range(11)]


# The state is a list of 16 bytes in column-major order: state[r + 4c].
def add_round_key(s, k):
    return [a ^ b for a, b in zip(s, k)]


def sub_bytes(s, box):
    return [box[b] for b in s]


def shift_rows(s, inverse=False):
    out = [0] * 16
    for r in range(4):
        for c in range(4):
            shift = -r if inverse else r
            out[r + 4 * c] = s[r + 4 * ((c + shift) % 4)]
    return out


def mix_columns(s, inverse=False):
    m = [14, 11, 13, 9] if inverse else [2, 3, 1, 1]
    out = []
    for c in range(4):
        col = s[4 * c:4 * c + 4]
        for r in range(4):
            v = 0
            for i in range(4):
                v ^= gmul(m[(i - r) % 4], col[i])
            out.append(v)
    return out


def encrypt_block(block, key, trace=False):
    rk = key_expansion(key)
    s = add_round_key(list(block), rk[0])
    for rnd in range(1, 11):
        s = sub_bytes(s, SBOX)
        s = shift_rows(s)
        if rnd != 10:
            s = mix_columns(s)           # last round has no MixColumns
        s = add_round_key(s, rk[rnd])
        if trace:
            print(f"  after round {rnd:2d}: {bytes(s).hex()}")
    return bytes(s)


def decrypt_block(block, key):
    rk = key_expansion(key)
    s = add_round_key(list(block), rk[10])
    for rnd in range(9, -1, -1):
        s = shift_rows(s, inverse=True)
        s = sub_bytes(s, INV_SBOX)
        s = add_round_key(s, rk[rnd])
        if rnd != 0:
            s = mix_columns(s, inverse=True)
    return bytes(s)


def main():
    print("S-box first row:", " ".join(f"{b:02x}" for b in SBOX[:16]))

    key = bytes.fromhex("2b7e151628aed2a6abf7158809cf4f3c")
    pt = bytes.fromhex("3243f6a8885a308d313198a2e0370734")
    print("\nFIPS-197 Appendix B")
    print("  key      :", key.hex())
    print("  plaintext:", pt.hex())
    ct = encrypt_block(pt, key, trace=True)
    print("  cipher   :", ct.hex(), "\n  expected :", "3925841d02dc09fbdc118597196a0b32")
    print("  decrypted:", decrypt_block(ct, key).hex())

    key = bytes(range(16))
    pt = bytes.fromhex("00112233445566778899aabbccddeeff")
    ct = encrypt_block(pt, key)
    print("\nFIPS-197 Appendix C.1")
    print("  cipher   :", ct.hex(), "\n  expected :", "69c4e0d86a7b0430d8cdb78070b4c55a")
    print("  decrypted:", decrypt_block(ct, key).hex())


if __name__ == "__main__":
    main()
