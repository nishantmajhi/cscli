# Course: CSC327 Cryptography
# Unit 2: Symmetric Ciphers - Feistel cipher structure
# A toy 16-bit block, 8-round Feistel network. Decryption uses the very same
# structure with the subkeys in reverse order, even though the round
# function F is not invertible.
# Run: python3 crypto_feistel_cipher.py

ROUNDS = 8


def round_function(half, subkey):
    """Any function works here; it does not need to be invertible."""
    x = (half * 0x9D + subkey) & 0xFF
    return ((x << 3) | (x >> 5)) & 0xFF ^ 0x5A


def subkeys(key16):
    return [((key16 >> (i % 16)) | (key16 << (16 - i % 16))) & 0xFF ^ i for i in range(ROUNDS)]


def feistel(block16, keys, trace=False):
    left, right = block16 >> 8, block16 & 0xFF
    for i, k in enumerate(keys):
        left, right = right, left ^ round_function(right, k)
        if trace:
            print(f"   round {i + 1}: L={left:02X} R={right:02X}")
    return (right << 8) | left            # undo the last swap


def main():
    key = 0xA3C5
    ks = subkeys(key)
    print("Subkeys:", [f"{k:02X}" for k in ks])
    plain = 0x4869                         # "Hi"
    print(f"Plaintext : {plain:04X}")
    cipher = feistel(plain, ks, trace=True)
    print(f"Ciphertext: {cipher:04X}")
    print("Decrypting with reversed subkeys:")
    back = feistel(cipher, ks[::-1], trace=True)
    print(f"Recovered : {back:04X}  ({bytes([back >> 8, back & 0xFF]).decode()})")


if __name__ == "__main__":
    main()
