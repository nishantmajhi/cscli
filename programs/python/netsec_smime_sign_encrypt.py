# Course: CSC416 Network Security
# Unit 5: S/MIME - signed and enveloped messages
# Sign: SHA-256 digest signed with the sender's RSA private key, placed in
# a multipart/signed structure. Envelope: a random content-encryption key
# encrypts the body (SHA-256 counter keystream + HMAC standing in for AES)
# and is itself encrypted with each recipient's RSA public key. Toy RSA
# keys from public Mersenne primes - never use these for real.
# Run: python3 netsec_smime_sign_encrypt.py

import base64
import hashlib
import hmac
import secrets

E = 65537


def keypair(p, q):
    return (p * q, E), (p * q, pow(E, -1, (p - 1) * (q - 1)))


SENDER_PUB, SENDER_PRIV = keypair(2 ** 521 - 1, 2 ** 607 - 1)
RCPT_PUB, RCPT_PRIV = keypair(2 ** 607 - 1, 2 ** 1279 - 1)


def rsa(key, m):
    return pow(m, key[1], key[0])


def stream(key, n):
    out, c = b"", 0
    while len(out) < n:
        out += hashlib.sha256(key + c.to_bytes(4, "big")).digest()
        c += 1
    return out[:n]


def sign_message(body):
    digest = hashlib.sha256(body).digest()
    sig = rsa(SENDER_PRIV, int.from_bytes(digest, "big"))
    sig_b64 = base64.b64encode(sig.to_bytes((sig.bit_length() + 7) // 8, "big")).decode()
    return ("Content-Type: multipart/signed; protocol=\"application/pkcs7-signature\";"
            " micalg=sha-256; boundary=\"sig\"\n\n--sig\n" + body.decode() +
            "\n--sig\nContent-Type: application/pkcs7-signature; name=smime.p7s\n\n" +
            "\n".join(sig_b64[i:i + 64] for i in range(0, len(sig_b64), 64)) + "\n--sig--\n")


def verify_message(body, sig_b64):
    sig = int.from_bytes(base64.b64decode(sig_b64), "big")
    return rsa(SENDER_PUB, sig) == int.from_bytes(hashlib.sha256(body).digest(), "big")


def envelope(body):
    cek = secrets.token_bytes(32)                       # content-encryption key
    ct = bytes(a ^ b for a, b in zip(body, stream(cek, len(body))))
    tag = hmac.new(cek, ct, hashlib.sha256).digest()
    wrapped = rsa(RCPT_PUB, int.from_bytes(cek, "big"))  # key transport to recipient
    return wrapped, ct, tag


def open_envelope(wrapped, ct, tag):
    cek = rsa(RCPT_PRIV, wrapped).to_bytes(32, "big")
    if not hmac.compare_digest(tag, hmac.new(cek, ct, hashlib.sha256).digest()):
        return None
    return bytes(a ^ b for a, b in zip(ct, stream(cek, len(ct))))


if __name__ == "__main__":
    body = b"Content-Type: text/plain\n\nTransfer Rs 50,000 to account 123 by Friday."
    signed = sign_message(body)
    print("Signed message (multipart/signed):")
    print("\n".join("   " + l for l in signed.splitlines()[:9]) + "\n   ...")
    sig_b64 = "".join(signed.split("smime.p7s\n\n")[1].split("\n--sig--")[0].split())
    print("Recipient verifies signature:", verify_message(body, sig_b64))
    print("Body altered to Rs 90,000   :", verify_message(body.replace(b"50", b"90"), sig_b64))
    wrapped, ct, tag = envelope(signed.encode())
    print(f"\nEnveloped: encrypted CEK ({wrapped.bit_length()} bits), ciphertext {len(ct)} bytes")
    print("Ciphertext starts:", base64.b64encode(ct[:24]).decode())
    out = open_envelope(wrapped, ct, tag)
    print("Recipient decrypts, first line:", out.decode().splitlines()[0][:60])
    print("Order used: sign first, then encrypt (signature hidden inside the envelope).")
