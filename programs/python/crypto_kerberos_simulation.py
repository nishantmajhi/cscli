# Course: CSC327 Cryptography
# Unit 5: Authentication - Kerberos version 4 style protocol
# Simulates the AS, TGS and a file server: the client gets a ticket-granting
# ticket, then a service ticket, then authenticates with an authenticator
# carrying a timestamp. Lifetimes and replay checks are enforced.
# Run: python3 crypto_kerberos_simulation.py

import hashlib
import hmac
import json
import secrets


def derive_key(password):
    return hashlib.pbkdf2_hmac("sha256", password.encode(), b"KERBEROS.REALM", 1000, 16)


def seal(key, obj):
    data = json.dumps(obj).encode()
    nonce = secrets.token_bytes(8)
    stream = b"".join(hashlib.sha256(key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(data) // 32 + 1))
    ct = bytes(a ^ b for a, b in zip(data, stream))
    return nonce + ct + hmac.new(key, nonce + ct, hashlib.sha256).digest()


def unseal(key, blob):
    nonce, ct, tag = blob[:8], blob[8:-32], blob[-32:]
    if not hmac.compare_digest(tag, hmac.new(key, nonce + ct, hashlib.sha256).digest()):
        raise ValueError("cannot decrypt: wrong key or tampered")
    stream = b"".join(hashlib.sha256(key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(ct) // 32 + 1))
    return json.loads(bytes(a ^ b for a, b in zip(ct, stream)))


class KDC:
    def __init__(self):
        self.users = {"alice": derive_key("alice-password")}
        self.k_tgs = secrets.token_bytes(16)
        self.services = {"fileserver": secrets.token_bytes(16)}

    def authentication_service(self, user, now):
        k_c_tgs = secrets.token_bytes(16)
        tgt = seal(self.k_tgs, {"user": user, "key": k_c_tgs.hex(), "time": now, "life": 3600})
        return seal(self.users[user], {"key": k_c_tgs.hex(), "tgt": tgt.hex()})

    def ticket_granting_service(self, service, tgt, authenticator, now):
        t = unseal(self.k_tgs, tgt)
        if now > t["time"] + t["life"]:
            raise PermissionError("TGT expired")
        a = unseal(bytes.fromhex(t["key"]), authenticator)
        if a["user"] != t["user"] or abs(now - a["time"]) > 300:
            raise PermissionError("bad authenticator")
        k_c_v = secrets.token_bytes(16)
        ticket = seal(self.services[service], {"user": t["user"], "key": k_c_v.hex(),
                                               "time": now, "life": 600})
        return seal(bytes.fromhex(t["key"]), {"key": k_c_v.hex(), "ticket": ticket.hex()})


class FileServer:
    def __init__(self, key):
        self.key = key
        self.seen = set()

    def request(self, ticket, authenticator, now):
        t = unseal(self.key, ticket)
        if now > t["time"] + t["life"]:
            raise PermissionError("service ticket expired")
        a = unseal(bytes.fromhex(t["key"]), authenticator)
        if a["user"] != t["user"] or abs(now - a["time"]) > 300:
            raise PermissionError("bad authenticator")
        if (a["user"], a["time"]) in self.seen:
            raise PermissionError("replayed authenticator")
        self.seen.add((a["user"], a["time"]))
        return seal(bytes.fromhex(t["key"]), {"time+1": a["time"] + 1})   # mutual auth


def main():
    kdc = KDC()
    fs = FileServer(kdc.services["fileserver"])
    now = 1000

    print("1-2. Client <-> AS: request TGT for alice")
    reply = unseal(derive_key("alice-password"), kdc.authentication_service("alice", now))
    k_c_tgs, tgt = bytes.fromhex(reply["key"]), bytes.fromhex(reply["tgt"])
    print("     client decrypts reply with key derived from password; has TGT")
    try:
        unseal(derive_key("wrong-guess"), kdc.authentication_service("alice", now))
    except ValueError as e:
        print(f"     (with a wrong password: {e})")

    print("3-4. Client <-> TGS: request ticket for fileserver")
    auth = seal(k_c_tgs, {"user": "alice", "time": now + 5})
    rep = unseal(k_c_tgs, kdc.ticket_granting_service("fileserver", tgt, auth, now + 5))
    k_c_v, ticket = bytes.fromhex(rep["key"]), bytes.fromhex(rep["ticket"])
    print("     got service ticket and session key", k_c_v.hex())

    print("5-6. Client <-> fileserver")
    auth_v = seal(k_c_v, {"user": "alice", "time": now + 10})
    proof = unseal(k_c_v, fs.request(ticket, auth_v, now + 10))
    print("     access granted; server proves itself with time+1 =", proof["time+1"])

    for label, args in [("replay of same authenticator", (ticket, auth_v, now + 12)),
                        ("ticket used after expiry", (ticket, seal(k_c_v, {"user": "alice",
                         "time": now + 700}), now + 700))]:
        try:
            fs.request(*args)
            print("    ", label, "-> accepted (!)")
        except PermissionError as e:
            print("    ", label, "->", e)


if __name__ == "__main__":
    main()
