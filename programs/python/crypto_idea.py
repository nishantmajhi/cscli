# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - International Data Encryption Algorithm (IDEA)
# 64-bit block, 128-bit key, 8.5 rounds mixing three incompatible group
# operations: XOR, addition mod 2^16 and multiplication mod 2^16 + 1.
# Verified against the standard test vector.
# Run: python3 crypto_idea.py

MASK = 0xFFFF


def mul(a, b):
    """Multiplication modulo 65537, where the value 0 stands for 2^16."""
    a = a or 0x10000
    b = b or 0x10000
    return (a * b % 0x10001) & MASK


def mul_inv(a):
    if a <= 1:
        return a                        # 0 (=65536) and 1 are self-inverse
    return pow(a, 0x10001 - 2, 0x10001)  # Fermat: a^(p-2) mod p


def add_inv(a):
    return (-a) & MASK


def encryption_keys(key128):
    """52 subkeys: take 16-bit chunks, rotate the key left by 25, repeat."""
    keys = []
    k = key128
    while len(keys) < 52:
        for i in range(8):
            keys.append((k >> (112 - 16 * i)) & MASK)
        k = ((k << 25) | (k >> 103)) & ((1 << 128) - 1)
    return keys[:52]


def decryption_keys(ek):
    dk = []
    for i in range(9):
        j = 6 * (8 - i)                 # use the encryption groups in reverse
        if i == 0 or i == 8:
            dk += [mul_inv(ek[j]), add_inv(ek[j + 1]), add_inv(ek[j + 2]), mul_inv(ek[j + 3])]
        else:
            dk += [mul_inv(ek[j]), add_inv(ek[j + 2]), add_inv(ek[j + 1]), mul_inv(ek[j + 3])]
        if i < 8:
            dk += [ek[j - 2], ek[j - 1]]
    return dk


def idea_block(block64, k):
    x1, x2, x3, x4 = [(block64 >> s) & MASK for s in (48, 32, 16, 0)]
    for r in range(8):
        z = k[6 * r:6 * r + 6]
        x1 = mul(x1, z[0])
        x2 = (x2 + z[1]) & MASK
        x3 = (x3 + z[2]) & MASK
        x4 = mul(x4, z[3])
        t0 = mul(x1 ^ x3, z[4])                 # multiply-add (MA) structure
        t1 = mul((t0 + (x2 ^ x4)) & MASK, z[5])
        t0 = (t0 + t1) & MASK
        x1 ^= t1
        x4 ^= t0
        x2, x3 = x3 ^ t1, x2 ^ t0               # middle words swapped
    z = k[48:52]                                # output transformation (half round)
    y1 = mul(x1, z[0])
    y2 = (x3 + z[1]) & MASK
    y3 = (x2 + z[2]) & MASK
    y4 = mul(x4, z[3])
    return (y1 << 48) | (y2 << 32) | (y3 << 16) | y4


def main():
    key = 0x00010002000300040005000600070008
    plain = 0x0000000100020003
    ek = encryption_keys(key)
    dk = decryption_keys(ek)
    print("First round keys:", " ".join(f"{z:04X}" for z in ek[:6]))
    c = idea_block(plain, ek)
    print(f"Plaintext : {plain:016X}")
    print(f"Ciphertext: {c:016X}  (expected 11FBED2B01986DE5)")
    print(f"Decrypted : {idea_block(c, dk):016X}")


if __name__ == "__main__":
    main()
