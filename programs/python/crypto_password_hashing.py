# Course: CSC327 Cryptography
# Unit 5: Authentication - Password-based authentication with salted hashes
# Stores salt + PBKDF2-HMAC-SHA256(password, salt, iterations) (PBKDF2 is
# implemented by hand and compared with hashlib), registers users and
# verifies logins; shows why unsalted hashes leak equal passwords.
# Run: python3 crypto_password_hashing.py

import hashlib
import hmac
import os


def pbkdf2_sha256(password, salt, iterations, dklen=32):
    """RFC 8018: T_i = U_1 xor U_2 xor ... xor U_c, U_1 = PRF(P, S || INT(i))."""
    out = b""
    block = 1
    while len(out) < dklen:
        u = hmac.new(password, salt + block.to_bytes(4, "big"), hashlib.sha256).digest()
        t = bytearray(u)
        for _ in range(iterations - 1):
            u = hmac.new(password, u, hashlib.sha256).digest()
            t = bytearray(a ^ b for a, b in zip(t, u))
        out += bytes(t)
        block += 1
    return out[:dklen]


class UserStore:
    ITERATIONS = 10000

    def __init__(self):
        self.db = {}

    def register(self, user, password):
        salt = os.urandom(16)                          # unique random salt per user
        digest = pbkdf2_sha256(password.encode(), salt, self.ITERATIONS)
        self.db[user] = (salt, digest)

    def login(self, user, password):
        if user not in self.db:
            return False
        salt, stored = self.db[user]
        attempt = pbkdf2_sha256(password.encode(), salt, self.ITERATIONS)
        return hmac.compare_digest(attempt, stored)    # constant-time comparison


def main():
    pw, salt = b"password", b"salt"
    mine = pbkdf2_sha256(pw, salt, 4096)
    ref = hashlib.pbkdf2_hmac("sha256", pw, salt, 4096)
    print("PBKDF2-HMAC-SHA256('password', 'salt', 4096):")
    print("  by hand :", mine.hex())
    print("  hashlib :", ref.hex(), "OK" if mine == ref else "MISMATCH")

    store = UserStore()
    store.register("sita", "Kathmandu@2024")
    store.register("hari", "123456")
    store.register("gita", "123456")
    print("\nStored records (salt, hash):")
    for user, (s, d) in store.db.items():
        print(f"  {user:5} {s.hex()}  {d.hex()[:32]}...")
    print("  hari and gita share a password but their hashes differ thanks to salt.")

    print("\nLogin attempts:")
    for user, p in [("sita", "Kathmandu@2024"), ("sita", "kathmandu@2024"), ("ram", "x")]:
        print(f"  {user}/{p}: {'success' if store.login(user, p) else 'denied'}")

    print("\nUnsalted SHA-256 (bad practice):")
    for user in ("hari", "gita"):
        print(f"  {user}: {hashlib.sha256(b'123456').hexdigest()[:32]}...  <- identical")


if __name__ == "__main__":
    main()
