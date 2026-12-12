# Course: CSC327 Cryptography
# Unit 7: Malicious Logic - Signature-based virus scanner (harmless simulation)
# Scans in-memory "files" for known byte signatures (with wildcards) and
# known-bad SHA-256 hashes, and uses entropy as a heuristic for packed or
# encrypted payloads. No real malware: signatures are made-up byte strings.
# Run: python3 crypto_virus_signature_scanner.py

import hashlib
import math
import random

# name -> signature in hex, "??" is a wildcard byte
SIGNATURES = {
    "Demo.Virus.A": "de ad be ef ?? 13 37",
    "Demo.Worm.Spread": "53 50 52 45 41 44 ?? ?? 4e 4f 57",      # "SPREAD??NOW"
    "Demo.Trojan.Keylog": "4b 45 59 4c 4f 47",                    # "KEYLOG"
}
EICAR_LIKE = b"HARMLESS-ANTIVIRUS-TEST-FILE"           # stand-in for the EICAR test string
BAD_HASHES = {hashlib.sha256(EICAR_LIKE).hexdigest(): "Demo.TestFile"}


def compile_sig(sig):
    return [None if b == "??" else int(b, 16) for b in sig.split()]


def match_at(data, pattern, pos):
    return all(p is None or data[pos + i] == p for i, p in enumerate(pattern))


def find_signature(data, pattern):
    for pos in range(len(data) - len(pattern) + 1):
        if match_at(data, pattern, pos):
            return pos
    return -1


def entropy(data):
    if not data:
        return 0.0
    counts = [0] * 256
    for b in data:
        counts[b] += 1
    return -sum(c / len(data) * math.log2(c / len(data)) for c in counts if c)


def scan(name, data, patterns):
    findings = []
    if hashlib.sha256(data).hexdigest() in BAD_HASHES:
        findings.append(f"hash match {BAD_HASHES[hashlib.sha256(data).hexdigest()]}")
    for vname, pat in patterns.items():
        pos = find_signature(data, pat)
        if pos >= 0:
            findings.append(f"{vname} at offset {pos}")
    e = entropy(data)
    if e > 7.5 and len(data) > 256:
        findings.append(f"heuristic: high entropy {e:.2f} bits/byte (packed/encrypted?)")
    status = "INFECTED" if findings else "clean"
    print(f"{name:18} {len(data):5d} B  entropy {e:4.2f}  {status}")
    for f in findings:
        print(f"{'':20}- {f}")


def main():
    rng = random.Random(1)
    patterns = {n: compile_sig(s) for n, s in SIGNATURES.items()}
    files = {
        "notes.txt": b"Lecture notes on malicious logic: viruses, worms, trojans." * 3,
        "game.exe": b"MZ\x90\x00" + bytes(100) + bytes.fromhex("deadbeef42 1337") + bytes(50),
        "update.bin": b"\x00\x01" + b"SPREAD" + b"XX" + b"NOW" + b"\x00" * 20,
        "test.com": EICAR_LIKE,
        "archive.zip": bytes(rng.randrange(256) for _ in range(2048)),
        "photo.ppm": b"P6 4 4 255 " + bytes(48),
        "plugin.dll": b"...KEYLOG module..." + bytes(30),
    }
    print("Signature database:", ", ".join(SIGNATURES), "+", len(BAD_HASHES), "hash(es)\n")
    for name, data in files.items():
        scan(name, data, patterns)


if __name__ == "__main__":
    main()
