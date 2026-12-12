# Course: CSC416 Network Security
# Unit 2: Remote user authentication using symmetric encryption
# A client and server share a secret key. Compares (1) a timestamp-based
# one-way login and (2) a nonce-based mutual challenge-response using
# HMAC-SHA256, and shows how nonces, timestamps and a replay cache stop
# replay and reflection attacks.
# Run: python3 netsec_remote_auth_symmetric.py

import hashlib
import hmac
import secrets

SHARED_KEY = hashlib.sha256(b"key provisioned to alice and the server").digest()
CLOCK_SKEW = 30                       # seconds accepted


def mac(key, *parts):
    return hmac.new(key, b"|".join(parts), hashlib.sha256).hexdigest()


class Server:
    def __init__(self):
        self.keys = {"alice": SHARED_KEY}
        self.seen = set()             # replay cache of (user, timestamp, tag)
        self.pending = {}

    def login_timestamp(self, user, ts, tag, now):
        key = self.keys.get(user)
        if key is None or abs(now - ts) > CLOCK_SKEW:
            return "REJECT (unknown user or stale timestamp)"
        if not hmac.compare_digest(tag, mac(key, b"login", user.encode(), str(ts).encode())):
            return "REJECT (bad MAC)"
        if (user, ts, tag) in self.seen:
            return "REJECT (replay detected)"
        self.seen.add((user, ts, tag))
        return "ACCEPT"

    def challenge(self, user):
        n = secrets.token_hex(8)
        self.pending[user] = n
        return n

    def respond(self, user, ns, response, nc):
        """Check the client's response to Ns, and prove our identity on Nc."""
        expected = mac(self.keys[user], b"client", user.encode(), ns.encode(), nc.encode())
        if self.pending.pop(user, None) != ns or not hmac.compare_digest(response, expected):
            return None
        return mac(self.keys[user], b"server", user.encode(), nc.encode(), ns.encode())


if __name__ == "__main__":
    srv = Server()
    now = 1_700_000_000
    tag = mac(SHARED_KEY, b"login", b"alice", str(now).encode())
    print("1) Timestamp login E/MAC_K(user, T):")
    print("   legitimate login       :", srv.login_timestamp("alice", now, tag, now + 2))
    print("   attacker replays it    :", srv.login_timestamp("alice", now, tag, now + 5))
    print("   replay after 5 minutes :", srv.login_timestamp("alice", now, tag, now + 300))
    print("   forged tag (wrong key) :", srv.login_timestamp(
        "alice", now + 9, mac(b"guess", b"login", b"alice", str(now + 9).encode()), now + 10))

    print("\n2) Mutual challenge-response:")
    ns = srv.challenge("alice")
    nc = secrets.token_hex(8)
    print(f"   S -> C : Ns = {ns}")
    resp = mac(SHARED_KEY, b"client", b"alice", ns.encode(), nc.encode())
    print(f"   C -> S : Nc = {nc}, HMAC(K, client|alice|Ns|Nc) = {resp[:16]}...")
    proof = srv.respond("alice", ns, resp, nc)
    ok = proof == mac(SHARED_KEY, b"server", b"alice", nc.encode(), ns.encode())
    print(f"   S -> C : HMAC(K, server|alice|Nc|Ns) = {proof[:16]}...  client verifies: {ok}")
    print("   replaying the old response:", "accepted" if srv.respond("alice", ns, resp, nc)
          else "rejected (nonce Ns already used)")
    print("   Direction labels 'client'/'server' in the MAC stop reflection attacks.")
