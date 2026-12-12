# Course: CSC416 Network Security
# Unit 2: User authentication - password strength checking
# Scores passwords by length, character classes, estimated entropy
# (log2(pool^length)), and replaces the entropy of common passwords and
# dictionary words (also in leetspeak) by the cost of guessing the word;
# then penalises keyboard sequences, repeats and personal info; estimates offline
# cracking time at 10^10 guesses per second.
# Run: python3 netsec_password_strength.py [password ...]   (default: built-in examples)

import math
import re
import sys

COMMON = {"password", "123456", "qwerty", "nepal", "kathmandu", "admin", "welcome",
          "iloveyou", "monkey", "dragon", "letmein", "football", "sunshine"}
# A few English words standing in for a full dictionary (~50,000 words = 15.6 bits each)
DICTIONARY = {"troubadour", "correct", "horse", "battery", "staple", "mountain", "river",
              "summer", "secret", "computer", "network", "security"}
COMMON_BITS, WORD_BITS = 10.0, math.log2(50_000)
LEET = str.maketrans("@4310$5!7", "aaeiosslt")
SEQUENCES = ["abcdefghijklmnopqrstuvwxyz", "0123456789", "qwertyuiop", "asdfghjkl", "zxcvbnm"]
GUESSES_PER_SECOND = 1e10


def pool_size(pw):
    pool = 0
    pool += 26 if re.search(r"[a-z]", pw) else 0
    pool += 26 if re.search(r"[A-Z]", pw) else 0
    pool += 10 if re.search(r"[0-9]", pw) else 0
    pool += 33 if re.search(r"[^a-zA-Z0-9]", pw) else 0
    return pool


def analyse(pw, personal=("sita", "1998")):
    problems = []
    per_char = math.log2(pool_size(pw)) if pw else 0.0
    bits = len(pw) * per_char
    low = pw.lower().translate(LEET)
    for words, cost, what in ((COMMON, COMMON_BITS, "common password"),
                              (DICTIONARY, WORD_BITS, "dictionary word")):
        for w in sorted(words, key=len, reverse=True):
            if w in low:
                problems.append(f"contains {what} '{w}'")
                low = low.replace(w, "")
                bits -= len(w) * per_char - cost       # a known word costs one guess
    for seq in SEQUENCES:
        for i in range(len(seq) - 3):
            if seq[i:i + 4] in pw.lower():
                problems.append(f"keyboard/alphabet sequence '{seq[i:i + 4]}'")
                bits -= 8
                break
    if re.search(r"(.)\1\1", pw):
        problems.append("character repeated 3+ times")
        bits -= 6
    for p in personal:
        if p in pw.lower():
            problems.append(f"contains personal info '{p}'")
            bits -= 10
    if len(pw) < 12:
        problems.append("shorter than 12 characters")
    bits = max(bits, 1.0)
    seconds = 2 ** bits / 2 / GUESSES_PER_SECOND
    verdict = "very weak" if bits < 28 else "weak" if bits < 45 else "fair" if bits < 60 else \
        "strong" if bits < 80 else "very strong"
    return bits, seconds, verdict, problems


def human(seconds):
    for unit, s in (("years", 31_557_600), ("days", 86_400), ("hours", 3600), ("minutes", 60)):
        if seconds >= s:
            v = seconds / s
            return f"{v:.3g} {unit}" if v < 1e6 else f"{v:.1e} {unit}"
    return f"{seconds:.2g} seconds"


if __name__ == "__main__":
    pws = sys.argv[1:] or ["nepal123", "P@ssw0rd", "sita1998", "qwerty!!!", "Tr0ub4dour&3",
                           "correct horse battery staple", "k8#Vq2!mZr$9Lw"]
    for pw in pws:
        bits, sec, verdict, problems = analyse(pw)
        print(f"{pw!r:32} ~{bits:5.1f} bits  {verdict:11} crack time ~ {human(sec)}")
        for p in problems:
            print(f"{'':34}- {p}")
