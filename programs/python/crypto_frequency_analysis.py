# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Cryptanalysis by frequency analysis
# Counts letter frequencies of a ciphertext, compares them with English
# using the chi-squared statistic and recovers a Caesar key automatically.
# Run: python3 crypto_frequency_analysis.py

# Relative frequencies (%) of letters in English text.
ENGLISH = [8.17, 1.49, 2.78, 4.25, 12.70, 2.23, 2.02, 6.09, 6.97, 0.15,
           0.77, 4.03, 2.41, 6.75, 7.51, 1.93, 0.10, 5.99, 6.33, 9.06,
           2.76, 0.98, 2.36, 0.15, 1.97, 0.07]


def letter_counts(text):
    counts = [0] * 26
    for ch in text.upper():
        if 'A' <= ch <= 'Z':
            counts[ord(ch) - 65] += 1
    return counts


def shift(text, k):
    out = []
    for ch in text.upper():
        out.append(chr((ord(ch) - 65 + k) % 26 + 65) if ch.isalpha() else ch)
    return "".join(out)


def chi_squared(text):
    counts = letter_counts(text)
    n = sum(counts)
    total = 0.0
    for i in range(26):
        expected = ENGLISH[i] / 100 * n
        total += (counts[i] - expected) ** 2 / expected
    return total


def main():
    plain = ("CRYPTOGRAPHY IS THE PRACTICE AND STUDY OF TECHNIQUES FOR SECURE "
             "COMMUNICATION IN THE PRESENCE OF THIRD PARTIES CALLED ADVERSARIES "
             "IT IS ABOUT CONSTRUCTING AND ANALYZING PROTOCOLS THAT PREVENT THE "
             "PUBLIC FROM READING PRIVATE MESSAGES")
    cipher = shift(plain, 11)
    print("Ciphertext:\n", cipher, "\n")

    counts = letter_counts(cipher)
    n = sum(counts)
    print("Letter  Count  Cipher%  English%")
    for i in range(26):
        bar = "#" * counts[i]
        print(f"  {chr(65 + i)}    {counts[i]:4d}   {100 * counts[i] / n:5.1f}    "
              f"{ENGLISH[i]:5.2f}  {bar}")

    print("\nChi-squared score of each candidate key (lower = more English):")
    scores = []
    for k in range(26):
        s = chi_squared(shift(cipher, -k))
        scores.append((s, k))
        print(f"  key {k:2d}: {s:9.2f}")
    best = min(scores)[1]
    print("\nMost likely key:", best)
    print("Recovered plaintext:\n", shift(cipher, -best))


if __name__ == "__main__":
    main()
