# Course: CSC416 Network Security
# Unit 8: Cloud security as a service - key management and envelope encryption
# A KMS keeps master keys (KEKs) that never leave it. To store an object,
# the client gets a fresh data key (DEK), encrypts the data locally,
# and stores the DEK only in wrapped (encrypted) form. Shows decryption,
# key rotation without re-encrypting data, crypto-shredding by deleting
# a key, and tamper detection. The cipher is a SHA-256 counter keystream
# with HMAC (encrypt-then-MAC) standing in for AES-GCM, using stdlib only.
# Run: python3 netsec_cloud_envelope_encryption.py

import hashlib
import hmac
import secrets


def seal(key, plaintext, aad=b""):
    nonce = secrets.token_bytes(12)
    enc_key = hmac.new(key, b"enc", hashlib.sha256).digest()
    mac_key = hmac.new(key, b"mac", hashlib.sha256).digest()
    stream = b"".join(hashlib.sha256(enc_key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(plaintext) // 32 + 1))
    ct = bytes(a ^ b for a, b in zip(plaintext, stream))
    tag = hmac.new(mac_key, aad + nonce + ct, hashlib.sha256).digest()[:16]
    return nonce + ct + tag


def unseal(key, blob, aad=b""):
    nonce, ct, tag = blob[:12], blob[12:-16], blob[-16:]
    enc_key = hmac.new(key, b"enc", hashlib.sha256).digest()
    mac_key = hmac.new(key, b"mac", hashlib.sha256).digest()
    if not hmac.compare_digest(tag, hmac.new(mac_key, aad + nonce + ct, hashlib.sha256).digest()[:16]):
        raise ValueError("authentication failed")
    stream = b"".join(hashlib.sha256(enc_key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(ct) // 32 + 1))
    return bytes(a ^ b for a, b in zip(ct, stream))


class KMS:
    def __init__(self):
        self.keys = {}                        # key id -> list of versions
        self.audit = []

    def create_key(self, kid):
        self.keys[kid] = [secrets.token_bytes(32)]

    def rotate(self, kid):
        self.keys[kid].append(secrets.token_bytes(32))

    def generate_data_key(self, kid):
        dek = secrets.token_bytes(32)
        v = len(self.keys[kid]) - 1
        self.audit.append(f"GenerateDataKey {kid} v{v}")
        return dek, (kid, v, seal(self.keys[kid][v], dek, kid.encode()))

    def decrypt_data_key(self, wrapped):
        kid, v, blob = wrapped
        if kid not in self.keys:
            raise KeyError("key deleted")
        self.audit.append(f"Decrypt {kid} v{v}")
        return unseal(self.keys[kid][v], blob, kid.encode())


if __name__ == "__main__":
    kms = KMS()
    kms.create_key("student-records")
    record = b"Roll 7: Sita Sharma, GPA 3.82"
    dek, wrapped = kms.generate_data_key("student-records")
    stored = {"ciphertext": seal(dek, record), "wrapped_dek": wrapped}
    del dek                                    # plaintext DEK is discarded after use
    print("Stored object: ciphertext", stored["ciphertext"].hex()[:40] + "...,",
          "wrapped DEK with key version", stored["wrapped_dek"][1])
    dek = kms.decrypt_data_key(stored["wrapped_dek"])
    print("Read back:", unseal(dek, stored["ciphertext"]))
    kms.rotate("student-records")
    print("After rotating the master key, old objects still open (old version kept):",
          unseal(kms.decrypt_data_key(stored["wrapped_dek"]), stored["ciphertext"]) == record)
    bad = bytearray(stored["ciphertext"])
    bad[15] ^= 1
    try:
        unseal(dek, bytes(bad))
    except ValueError as e:
        print("Tampered ciphertext:", e)
    del kms.keys["student-records"]            # crypto-shredding
    try:
        kms.decrypt_data_key(stored["wrapped_dek"])
    except KeyError as e:
        print("After deleting the master key:", e, "- the data is unrecoverable")
    print("KMS audit log:", kms.audit)
