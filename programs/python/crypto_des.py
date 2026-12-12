# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Data Encryption Standard (DES) and Triple DES
# Full educational DES: initial permutation, key schedule (PC-1, shifts,
# PC-2), 16 Feistel rounds with E-expansion, S-boxes and P-permutation.
# Checked against the classic test vector; also shows 3DES (EDE).
# Run: python3 crypto_des.py

IP = [58, 50, 42, 34, 26, 18, 10, 2, 60, 52, 44, 36, 28, 20, 12, 4,
      62, 54, 46, 38, 30, 22, 14, 6, 64, 56, 48, 40, 32, 24, 16, 8,
      57, 49, 41, 33, 25, 17, 9, 1, 59, 51, 43, 35, 27, 19, 11, 3,
      61, 53, 45, 37, 29, 21, 13, 5, 63, 55, 47, 39, 31, 23, 15, 7]
FP = [IP.index(i) + 1 for i in range(1, 65)]          # inverse of IP

E = [32, 1, 2, 3, 4, 5, 4, 5, 6, 7, 8, 9, 8, 9, 10, 11, 12, 13,
     12, 13, 14, 15, 16, 17, 16, 17, 18, 19, 20, 21, 20, 21, 22, 23, 24, 25,
     24, 25, 26, 27, 28, 29, 28, 29, 30, 31, 32, 1]

P = [16, 7, 20, 21, 29, 12, 28, 17, 1, 15, 23, 26, 5, 18, 31, 10,
     2, 8, 24, 14, 32, 27, 3, 9, 19, 13, 30, 6, 22, 11, 4, 25]

PC1 = [57, 49, 41, 33, 25, 17, 9, 1, 58, 50, 42, 34, 26, 18,
       10, 2, 59, 51, 43, 35, 27, 19, 11, 3, 60, 52, 44, 36,
       63, 55, 47, 39, 31, 23, 15, 7, 62, 54, 46, 38, 30, 22,
       14, 6, 61, 53, 45, 37, 29, 21, 13, 5, 28, 20, 12, 4]

PC2 = [14, 17, 11, 24, 1, 5, 3, 28, 15, 6, 21, 10,
       23, 19, 12, 4, 26, 8, 16, 7, 27, 20, 13, 2,
       41, 52, 31, 37, 47, 55, 30, 40, 51, 45, 33, 48,
       44, 49, 39, 56, 34, 53, 46, 42, 50, 36, 29, 32]

SHIFTS = [1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1]

SBOX = [
    [[14, 4, 13, 1, 2, 15, 11, 8, 3, 10, 6, 12, 5, 9, 0, 7],
     [0, 15, 7, 4, 14, 2, 13, 1, 10, 6, 12, 11, 9, 5, 3, 8],
     [4, 1, 14, 8, 13, 6, 2, 11, 15, 12, 9, 7, 3, 10, 5, 0],
     [15, 12, 8, 2, 4, 9, 1, 7, 5, 11, 3, 14, 10, 0, 6, 13]],
    [[15, 1, 8, 14, 6, 11, 3, 4, 9, 7, 2, 13, 12, 0, 5, 10],
     [3, 13, 4, 7, 15, 2, 8, 14, 12, 0, 1, 10, 6, 9, 11, 5],
     [0, 14, 7, 11, 10, 4, 13, 1, 5, 8, 12, 6, 9, 3, 2, 15],
     [13, 8, 10, 1, 3, 15, 4, 2, 11, 6, 7, 12, 0, 5, 14, 9]],
    [[10, 0, 9, 14, 6, 3, 15, 5, 1, 13, 12, 7, 11, 4, 2, 8],
     [13, 7, 0, 9, 3, 4, 6, 10, 2, 8, 5, 14, 12, 11, 15, 1],
     [13, 6, 4, 9, 8, 15, 3, 0, 11, 1, 2, 12, 5, 10, 14, 7],
     [1, 10, 13, 0, 6, 9, 8, 7, 4, 15, 14, 3, 11, 5, 2, 12]],
    [[7, 13, 14, 3, 0, 6, 9, 10, 1, 2, 8, 5, 11, 12, 4, 15],
     [13, 8, 11, 5, 6, 15, 0, 3, 4, 7, 2, 12, 1, 10, 14, 9],
     [10, 6, 9, 0, 12, 11, 7, 13, 15, 1, 3, 14, 5, 2, 8, 4],
     [3, 15, 0, 6, 10, 1, 13, 8, 9, 4, 5, 11, 12, 7, 2, 14]],
    [[2, 12, 4, 1, 7, 10, 11, 6, 8, 5, 3, 15, 13, 0, 14, 9],
     [14, 11, 2, 12, 4, 7, 13, 1, 5, 0, 15, 10, 3, 9, 8, 6],
     [4, 2, 1, 11, 10, 13, 7, 8, 15, 9, 12, 5, 6, 3, 0, 14],
     [11, 8, 12, 7, 1, 14, 2, 13, 6, 15, 0, 9, 10, 4, 5, 3]],
    [[12, 1, 10, 15, 9, 2, 6, 8, 0, 13, 3, 4, 14, 7, 5, 11],
     [10, 15, 4, 2, 7, 12, 9, 5, 6, 1, 13, 14, 0, 11, 3, 8],
     [9, 14, 15, 5, 2, 8, 12, 3, 7, 0, 4, 10, 1, 13, 11, 6],
     [4, 3, 2, 12, 9, 5, 15, 10, 11, 14, 1, 7, 6, 0, 8, 13]],
    [[4, 11, 2, 14, 15, 0, 8, 13, 3, 12, 9, 7, 5, 10, 6, 1],
     [13, 0, 11, 7, 4, 9, 1, 10, 14, 3, 5, 12, 2, 15, 8, 6],
     [1, 4, 11, 13, 12, 3, 7, 14, 10, 15, 6, 8, 0, 5, 9, 2],
     [6, 11, 13, 8, 1, 4, 10, 7, 9, 5, 0, 15, 14, 2, 3, 12]],
    [[13, 2, 8, 4, 6, 15, 11, 1, 10, 9, 3, 14, 5, 0, 12, 7],
     [1, 15, 13, 8, 10, 3, 7, 4, 12, 5, 6, 11, 0, 14, 9, 2],
     [7, 11, 4, 1, 9, 12, 14, 2, 0, 6, 10, 13, 15, 3, 5, 8],
     [2, 1, 14, 7, 4, 10, 8, 13, 15, 12, 9, 0, 3, 5, 6, 11]],
]


def permute(value, table, in_bits):
    """Bit i of the output = bit table[i] of the input (bits numbered 1 from the left)."""
    out = 0
    for pos in table:
        out = (out << 1) | ((value >> (in_bits - pos)) & 1)
    return out


def rotl28(x, n):
    return ((x << n) | (x >> (28 - n))) & 0xFFFFFFF


def key_schedule(key64):
    cd = permute(key64, PC1, 64)          # 56 bits, parity bits dropped
    c, d = cd >> 28, cd & 0xFFFFFFF
    subkeys = []
    for s in SHIFTS:
        c, d = rotl28(c, s), rotl28(d, s)
        subkeys.append(permute((c << 28) | d, PC2, 56))   # 48-bit round key
    return subkeys


def f(r32, k48):
    x = permute(r32, E, 32) ^ k48          # expand to 48 bits, mix with key
    out = 0
    for i in range(8):                     # eight 6-bit chunks -> S-boxes
        chunk = (x >> (42 - 6 * i)) & 0x3F
        row = ((chunk >> 4) & 2) | (chunk & 1)     # outer bits
        col = (chunk >> 1) & 0xF                   # middle 4 bits
        out = (out << 4) | SBOX[i][row][col]
    return permute(out, P, 32)


def des_block(block64, subkeys, trace=False):
    x = permute(block64, IP, 64)
    left, right = x >> 32, x & 0xFFFFFFFF
    for i, k in enumerate(subkeys):
        left, right = right, left ^ f(right, k)       # one Feistel round
        if trace:
            print(f"  round {i + 1:2d}: L={left:08X} R={right:08X} K={k:012X}")
    return permute((right << 32) | left, FP, 64)       # final swap + IP^-1


def des_encrypt(block, key, trace=False):
    return des_block(block, key_schedule(key), trace)


def des_decrypt(block, key):
    return des_block(block, key_schedule(key)[::-1])   # same rounds, reversed keys


def tdes_encrypt(block, k1, k2, k3):
    return des_encrypt(des_decrypt(des_encrypt(block, k1), k2), k3)


def tdes_decrypt(block, k1, k2, k3):
    return des_decrypt(des_encrypt(des_decrypt(block, k3), k2), k1)


def main():
    key = 0x133457799BBCDFF1
    plain = 0x0123456789ABCDEF
    print(f"Key       : {key:016X}")
    print(f"Plaintext : {plain:016X}")
    print("Round trace:")
    cipher = des_encrypt(plain, key, trace=True)
    print(f"Ciphertext: {cipher:016X}  (expected 85E813540F0AB405)")
    print(f"Decrypted : {des_decrypt(cipher, key):016X}")

    # FIPS 81 / NBS test: key 0123456789ABCDEF, "Now is t" -> 3FA40E8A984D4815
    k = 0x0123456789ABCDEF
    p = int.from_bytes(b"Now is t", "big")
    print(f"\nDES('Now is t') = {des_encrypt(p, k):016X}  (expected 3FA40E8A984D4815)")

    k1, k2, k3 = 0x0123456789ABCDEF, 0x23456789ABCDEF01, 0x456789ABCDEF0123
    p3 = int.from_bytes(b"The qufc", "big")
    c3 = tdes_encrypt(p3, k1, k2, k3)
    print("\nTriple DES (EDE, three keys)")
    print(f"  ciphertext: {c3:016X}  (expected A826FD8CE53B855F)")
    print(f"  decrypted : {tdes_decrypt(c3, k1, k2, k3).to_bytes(8, 'big')}")
    print("  with k1 = k2 = k3, 3DES reduces to single DES:",
          tdes_encrypt(plain, key, key, key) == cipher)


if __name__ == "__main__":
    main()
