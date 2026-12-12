# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Breaking the Vigenere cipher
# Uses the index of coincidence to guess the key length, then a chi-squared
# frequency test on each column to recover every key letter.
# Run: python3 crypto_vigenere_cryptanalysis.py

ENGLISH = [8.17, 1.49, 2.78, 4.25, 12.70, 2.23, 2.02, 6.09, 6.97, 0.15,
           0.77, 4.03, 2.41, 6.75, 7.51, 1.93, 0.10, 5.99, 6.33, 9.06,
           2.76, 0.98, 2.36, 0.15, 1.97, 0.07]

PLAIN = ("It was the best of times it was the worst of times it was the age of "
         "wisdom it was the age of foolishness it was the epoch of belief it was "
         "the epoch of incredulity it was the season of light it was the season "
         "of darkness it was the spring of hope it was the winter of despair we "
         "had everything before us we had nothing before us we were all going "
         "direct to heaven we were all going direct the other way")


def vigenere(text, key, sign=1):
    letters = [c for c in text.upper() if c.isalpha()]
    return "".join(chr((ord(c) - 65 + sign * (ord(key[i % len(key)]) - 65)) % 26 + 65)
                   for i, c in enumerate(letters))


def index_of_coincidence(s):
    n = len(s)
    counts = [s.count(chr(65 + i)) for i in range(26)]
    return sum(f * (f - 1) for f in counts) / (n * (n - 1)) if n > 1 else 0


def best_shift(column):
    n = len(column)
    best = None
    for k in range(26):
        chi = 0.0
        for i in range(26):
            observed = column.count(chr((i + k) % 26 + 65))
            expected = ENGLISH[i] / 100 * n
            chi += (observed - expected) ** 2 / expected
        if best is None or chi < best[0]:
            best = (chi, k)
    return best[1]


def main():
    key = "LEMON"
    cipher = vigenere(PLAIN, key)
    print("Ciphertext:", cipher[:60], "...")
    print("IC of English ~ 0.066, IC of random text ~ 0.038\n")

    print("Key length  average IC of columns")
    avg = {}
    for m in range(1, 11):
        cols = [cipher[i::m] for i in range(m)]
        avg[m] = sum(index_of_coincidence(c) for c in cols) / m
        print(f"   {m:2d}         {avg[m]:.4f}")
    # choose the smallest length whose IC looks like English
    guess = next(m for m in range(1, 11) if avg[m] > 0.058)
    print("\nGuessed key length:", guess)

    recovered = "".join(chr(65 + best_shift(cipher[i::guess])) for i in range(guess))
    print("Recovered key     :", recovered)
    print("Decrypted start   :", vigenere(cipher, recovered, -1)[:60], "...")


if __name__ == "__main__":
    main()
