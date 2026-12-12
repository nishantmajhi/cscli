# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Caesar (shift) cipher
# Encrypts and decrypts with C = (P + k) mod 26 and shows a brute-force
# attack that tries all 25 possible keys.
# Run: python3 crypto_caesar_cipher.py


def caesar_encrypt(plaintext, key):
    result = []
    for ch in plaintext:
        if ch.isupper():
            result.append(chr((ord(ch) - ord('A') + key) % 26 + ord('A')))
        elif ch.islower():
            result.append(chr((ord(ch) - ord('a') + key) % 26 + ord('a')))
        else:
            result.append(ch)          # spaces and punctuation unchanged
    return "".join(result)


def caesar_decrypt(ciphertext, key):
    return caesar_encrypt(ciphertext, -key)


def brute_force(ciphertext):
    """Only 25 keys exist, so an attacker simply tries them all."""
    for key in range(1, 26):
        print(f"  key {key:2d}: {caesar_decrypt(ciphertext, key)}")


def main():
    message = "Meet me after the toga party"
    key = 3
    cipher = caesar_encrypt(message, key)
    print("Plaintext :", message)
    print("Key       :", key)
    print("Ciphertext:", cipher)
    print("Decrypted :", caesar_decrypt(cipher, key))

    print("\nBrute-force attack on the ciphertext:")
    brute_force(cipher)


if __name__ == "__main__":
    main()
