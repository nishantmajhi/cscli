# Course: CSC327 Cryptography
# Unit 1/2: Modern Ciphers - Stream cipher RC4
# Key-scheduling algorithm (KSA) and pseudo-random generation (PRGA);
# ciphertext = plaintext XOR keystream. Checked with known test vectors.
# Run: python3 crypto_rc4_stream_cipher.py


def ksa(key):
    s = list(range(256))
    j = 0
    for i in range(256):
        j = (j + s[i] + key[i % len(key)]) % 256
        s[i], s[j] = s[j], s[i]
    return s


def prga(s, n):
    i = j = 0
    out = []
    for _ in range(n):
        i = (i + 1) % 256
        j = (j + s[i]) % 256
        s[i], s[j] = s[j], s[i]
        out.append(s[(s[i] + s[j]) % 256])
    return bytes(out)


def rc4(key, data):
    stream = prga(ksa(key), len(data))
    return bytes(d ^ k for d, k in zip(data, stream))


def main():
    vectors = [(b"Key", b"Plaintext", "bbf316e8d940af0ad3"),
               (b"Wiki", b"pedia", "1021bf0420"),
               (b"Secret", b"Attack at dawn", "45a01f645fc35b383552544b9bf5")]
    for key, pt, expected in vectors:
        ct = rc4(key, pt)
        print(f"key={key!r:10} plaintext={pt!r:18} cipher={ct.hex()}  "
              f"{'OK' if ct.hex() == expected else 'expected ' + expected}")
        print(f"{'':12}decrypted={rc4(key, ct)!r}")
    print("\nFirst 16 keystream bytes for key 'Key':", prga(ksa(b"Key"), 16).hex())


if __name__ == "__main__":
    main()
