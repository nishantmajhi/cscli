# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Polyalphabetic (Vigenere) cipher
# Repeating-key Vigenere and the autokey variant, plus the Vigenere tableau.
# Run: python3 crypto_vigenere_cipher.py


def vigenere(text, key, sign=+1):
    letters = [ch for ch in text.upper() if ch.isalpha()]
    out = []
    for i, ch in enumerate(letters):
        k = ord(key[i % len(key)].upper()) - 65
        out.append(chr((ord(ch) - 65 + sign * k) % 26 + 65))
    return "".join(out)


def autokey_encrypt(text, key):
    letters = [ch for ch in text.upper() if ch.isalpha()]
    stream = (key.upper() + "".join(letters))[:len(letters)]   # key then plaintext
    return "".join(chr((ord(p) + ord(k) - 130) % 26 + 65) for p, k in zip(letters, stream))


def autokey_decrypt(cipher, key):
    stream = list(key.upper())
    out = []
    for i, c in enumerate(cipher):
        p = chr((ord(c) - ord(stream[i])) % 26 + 65)
        out.append(p)
        stream.append(p)           # recovered plaintext extends the key
    return "".join(out)


def main():
    print("Vigenere tableau (first 6 rows):")
    for r in range(6):
        print("  ", "".join(chr((r + c) % 26 + 65) for c in range(26)))

    msg = "we are discovered save yourself"
    key = "deceptive"
    c = vigenere(msg, key)
    print("\nPlaintext :", msg)
    print("Key       :", key)
    print("Ciphertext:", c, "\n  (expected ZICVTWQNGRZGVTWAVZHCQYGLMGJ)")
    print("Decrypted :", vigenere(c, key, -1))

    ca = autokey_encrypt(msg, key)
    print("\nAutokey ciphertext:", ca)
    print("Autokey decrypted :", autokey_decrypt(ca, key))


if __name__ == "__main__":
    main()
