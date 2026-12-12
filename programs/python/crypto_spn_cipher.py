# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Substitution-Permutation Network (SPN)
# The classic 16-bit SPN from Stinson / Heys: key mixing, 4-bit S-boxes and
# a bit permutation per round. Shows the avalanche effect of one bit flip.
# Run: python3 crypto_spn_cipher.py

SBOX = [0xE, 0x4, 0xD, 0x1, 0x2, 0xF, 0xB, 0x8, 0x3, 0xA, 0x6, 0xC, 0x5, 0x9, 0x0, 0x7]
INV_SBOX = [SBOX.index(i) for i in range(16)]
PERM = [0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15]   # bit i -> PERM[i]


def substitute(x, box):
    return sum(box[(x >> (4 * i)) & 0xF] << (4 * i) for i in range(4))


def permute(x):
    out = 0
    for i in range(16):
        if x >> (15 - i) & 1:
            out |= 1 << (15 - PERM[i])
    return out


def round_keys(key32):
    """Stinson: round key r is 16 consecutive bits starting at bit 4r."""
    return [(key32 >> (16 - 4 * r)) & 0xFFFF for r in range(5)]


def encrypt(x, keys):
    for r in range(3):
        x = permute(substitute(x ^ keys[r], SBOX))
    x = substitute(x ^ keys[3], SBOX)      # last round has no permutation
    return x ^ keys[4]


def decrypt(y, keys):
    y = substitute(y ^ keys[4], INV_SBOX) ^ keys[3]
    for r in (2, 1, 0):
        y = substitute(permute(y), INV_SBOX) ^ keys[r]   # the permutation is its own inverse
    return y


def main():
    key = 0x3A94D63F
    keys = round_keys(key)
    print("Round keys:", [f"{k:04X}" for k in keys])
    x = 0x26B7
    y = encrypt(x, keys)
    print(f"Plaintext  {x:016b} ({x:04X})")
    print(f"Ciphertext {y:016b} ({y:04X})  (Stinson example gives BCD6)")
    print(f"Decrypted  {decrypt(y, keys):04X}")

    print("\nAvalanche: flip one plaintext bit")
    for bit in range(0, 16, 5):
        x2 = x ^ (1 << bit)
        y2 = encrypt(x2, keys)
        print(f"  flip bit {bit:2d}: cipher {y2:04X}, {bin(y ^ y2).count('1')} of 16 bits changed")


if __name__ == "__main__":
    main()
