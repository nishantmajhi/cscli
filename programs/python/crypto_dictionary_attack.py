# Course: CSC327 Cryptography
# Unit 5: Authentication - Dictionary attacks on password hashes
# Cracks a leaked table of unsalted SHA-256 hashes using a word list with
# common mangling rules, then shows how salts force per-user work and how
# slow hashing raises the cost further.
# Run: python3 crypto_dictionary_attack.py

import hashlib
import time

WORDLIST = ["password", "123456", "qwerty", "nepal", "kathmandu", "dragon", "monkey",
            "letmein", "football", "everest", "sunshine", "admin", "welcome"]


def mangle(word):
    """Typical rules: capitalise, append digits/year, leet-speak."""
    yield word
    yield word.capitalize()
    yield word.upper()
    for suffix in ("1", "123", "!", "2024", "@123"):
        yield word + suffix
        yield word.capitalize() + suffix
    yield word.replace("a", "@").replace("o", "0").replace("e", "3")


def sha(s):
    return hashlib.sha256(s.encode()).hexdigest()


def main():
    secret = {"ram": "Nepal123", "sita": "k@thm@ndu", "hari": "Tr0ub4dor&3xyzzy",
              "gita": "everest2024", "shyam": "123456"}
    leaked = {u: sha(p) for u, p in secret.items()}       # what the attacker stole

    print("Attack on unsalted hashes:")
    start = time.perf_counter()
    lookup = {}
    tried = 0
    for w in WORDLIST:
        for cand in mangle(w):
            lookup[sha(cand)] = cand                     # one hash per guess, reused for all users
            tried += 1
    for user, hsh in leaked.items():
        print(f"  {user:6} -> {lookup.get(hsh, '(not found)')}")
    print(f"  {tried} guesses hashed once, in {time.perf_counter() - start:.3f} s")

    print("\nWith per-user salts the attacker must redo every guess for every user:")
    salts = {u: f"salt-{u}" for u in secret}
    salted = {u: sha(salts[u] + p) for u, p in secret.items()}
    work = 0
    for user, hsh in salted.items():
        found = None
        for w in WORDLIST:
            for cand in mangle(w):
                work += 1
                if sha(salts[user] + cand) == hsh:
                    found = cand
        print(f"  {user:6} -> {found or '(not found)'}")
    print(f"  total hash computations: {work} (vs {tried} unsalted)")

    t = time.perf_counter()
    hashlib.pbkdf2_hmac("sha256", b"guess", b"salt", 100000)
    print(f"\nOne PBKDF2 guess with 100000 iterations takes {time.perf_counter() - t:.3f} s:"
          " slow hashes make dictionaries expensive.")
    print("Defence: long random passphrases are not in any dictionary (see 'hari').")


if __name__ == "__main__":
    main()
