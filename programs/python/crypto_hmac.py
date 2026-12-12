# Course: CSC327 Cryptography
# Unit 4: Message Authentication Codes - HMAC
# HMAC(K, m) = H((K' xor opad) || H((K' xor ipad) || m)) written by hand,
# checked against Python's hmac module and the RFC 4231 / RFC 2202 vectors.
# Run: python3 crypto_hmac.py

import hashlib
import hmac


def my_hmac(key, message, hash_name="sha256"):
    h = lambda data: hashlib.new(hash_name, data).digest()
    block = hashlib.new(hash_name).block_size          # 64 bytes for SHA-1/SHA-256
    if len(key) > block:
        key = h(key)                                   # long keys are hashed first
    key = key.ljust(block, b"\x00")
    ipad = bytes(k ^ 0x36 for k in key)
    opad = bytes(k ^ 0x5C for k in key)
    return h(opad + h(ipad + message)).hex()


def main():
    key, msg = b"Jefe", b"what do ya want for nothing?"
    mine = my_hmac(key, msg)
    print("HMAC-SHA256('Jefe', 'what do ya want for nothing?')")
    print("  by hand :", mine)
    print("  hmac lib:", hmac.new(key, msg, hashlib.sha256).hexdigest())
    print("  RFC 4231:", "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843")

    print("\nHMAC-SHA1 RFC 2202 test 1 (key = 20 x 0x0b, 'Hi There'):")
    print("  by hand :", my_hmac(b"\x0b" * 20, b"Hi There", "sha1"))
    print("  expected:", "b617318655057264e28bc0b6fb378c8ef146be00")

    print("\nMessage authentication: the receiver recomputes the tag")
    k = b"shared-secret"
    m = b"Transfer 100 to Bob"
    tag = my_hmac(k, m)
    for received in (m, b"Transfer 900 to Bob"):
        ok = hmac.compare_digest(tag, my_hmac(k, received))
        print(f"  {received!r}: {'authentic' if ok else 'REJECTED'}")


if __name__ == "__main__":
    main()
