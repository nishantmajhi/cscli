# Course: CSC327 Cryptography
# Unit 5: Authentication - Challenge-response authentication
# The server sends a fresh random nonce; the client proves knowledge of the
# shared secret by returning HMAC(secret, nonce). The password never crosses
# the network and a replayed response is rejected.
# Run: python3 crypto_challenge_response.py

import hashlib
import hmac
import secrets


class Server:
    def __init__(self):
        self.secrets = {"alice": b"correct horse battery staple"}
        self.pending = {}

    def challenge(self, user):
        nonce = secrets.token_hex(16)
        self.pending[user] = nonce
        return nonce

    def verify(self, user, response):
        nonce = self.pending.pop(user, None)        # each nonce is usable once
        if nonce is None or user not in self.secrets:
            return False
        expected = hmac.new(self.secrets[user], nonce.encode(), hashlib.sha256).hexdigest()
        return hmac.compare_digest(expected, response)


def client_response(secret, nonce):
    return hmac.new(secret, nonce.encode(), hashlib.sha256).hexdigest()


def main():
    server = Server()
    secret = b"correct horse battery staple"

    n = server.challenge("alice")
    r = client_response(secret, n)
    print("Server -> Alice : challenge", n)
    print("Alice  -> Server: response ", r)
    print("Server          :", "ACCEPT" if server.verify("alice", r) else "REJECT")

    print("\nEve replays the captured response:")
    server.challenge("alice")                       # new nonce issued
    print("Server          :", "ACCEPT" if server.verify("alice", r) else "REJECT")

    print("\nEve guesses the secret:")
    n = server.challenge("alice")
    print("Server          :", "ACCEPT" if server.verify(
        "alice", client_response(b"password123", n)) else "REJECT")


if __name__ == "__main__":
    main()
