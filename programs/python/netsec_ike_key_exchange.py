# Course: CSC416 Network Security
# Unit 6: Internet Key Exchange (IKEv2)
# IKE_SA_INIT: Diffie-Hellman (RFC 3526 group 14) with nonces and a
# stateless COOKIE against flooding; then SKEYSEED = prf(Ni | Nr, g^ir) and
# prf+ expands it into SK_d, SK_ai, SK_ar, SK_ei, SK_er, SK_pi, SK_pr
# (RFC 7296, HMAC-SHA256). IKE_AUTH proves identity with a pre-shared key,
# and a child SA's ESP keys are derived from SK_d.
# Run: python3 netsec_ike_key_exchange.py

import hashlib
import hmac
import random

P = int("FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22"
        "514A08798E3404DDEF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245E485B576625E7EC6"
        "F44C42E9A637ED6B0BFF5CB6F406B7EDEE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3D"
        "C2007CB8A163BF0598DA48361C55D39A69163FA8FD24CF5F83655D23DCA3AD961C62F356208552BB"
        "9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3BE39E772C180E8603"
        "9B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183995497CEA956AE515D2261898FA0510"
        "15728E5A8AACAA68FFFFFFFFFFFFFFFF", 16)
G = 2
rng = random.Random(7)                       # seeded only for a repeatable demo
PSK = b"branch-office-pre-shared-key"
COOKIE_SECRET = b"responder local secret (rotated often)"


def prf(key, data):
    return hmac.new(key, data, hashlib.sha256).digest()


def prf_plus(key, seed, n):
    out, t, i = b"", b"", 1
    while len(out) < n:
        t = prf(key, t + seed + bytes([i]))
        out += t
        i += 1
    return out[:n]


def cookie(ni, ip, spi_i):
    return prf(COOKIE_SECRET, ni + ip.encode() + spi_i)[:16]


if __name__ == "__main__":
    spi_i, spi_r = rng.randbytes(8), rng.randbytes(8)
    ni, nr = rng.randbytes(32), rng.randbytes(32)
    xi, xr = rng.randrange(2, P - 2), rng.randrange(2, P - 2)
    print("IKE_SA_INIT #1  I -> R : SAi1, KEi, Ni")
    c = cookie(ni, "198.51.100.5", spi_i)
    print(f"                R -> I : N(COOKIE) = {c.hex()}  (R keeps no state yet)")
    print("IKE_SA_INIT #2  I -> R : N(COOKIE), SAi1, KEi, Ni")
    print("                R checks cookie:", hmac.compare_digest(c, cookie(ni, "198.51.100.5", spi_i)),
          "-> only now computes g^xr (anti-clogging)")
    gi, gr = pow(G, xi, P), pow(G, xr, P)
    print("                R -> I : SAr1, KEr, Nr")
    g_ir_i = pow(gr, xi, P).to_bytes(256, "big")
    g_ir_r = pow(gi, xr, P).to_bytes(256, "big")
    print("Both sides share g^ir:", g_ir_i == g_ir_r)
    skeyseed = prf(ni + nr, g_ir_i)
    keys = prf_plus(skeyseed, ni + nr + spi_i + spi_r, 7 * 32)
    names = ["SK_d", "SK_ai", "SK_ar", "SK_ei", "SK_er", "SK_pi", "SK_pr"]
    sk = {n: keys[i * 32:(i + 1) * 32] for i, n in enumerate(names)}
    print("SKEYSEED =", skeyseed.hex())
    for n in names:
        print(f"   {n:6} = {sk[n].hex()[:32]}...")
    msg1 = b"IKE_SA_INIT request bytes" + ni
    auth_i = prf(prf(PSK, b"Key Pad for IKEv2"), msg1 + nr + prf(sk["SK_pi"], b"ID_i=branch"))
    expected = prf(prf(PSK, b"Key Pad for IKEv2"), msg1 + nr + prf(sk["SK_pi"], b"ID_i=branch"))
    print("\nIKE_AUTH  I -> R : SK{IDi, AUTH, SAi2, TSi, TSr}  AUTH verified:",
          hmac.compare_digest(auth_i, expected))
    wrong = prf(prf(b"guessed psk", b"Key Pad for IKEv2"), msg1 + nr + prf(sk["SK_pi"], b"ID_i=branch"))
    print("          impostor with the wrong PSK verified:", hmac.compare_digest(wrong, expected))
    child = prf_plus(sk["SK_d"], ni + nr, 4 * 32)
    print("\nCHILD_SA (ESP) keys from SK_d:")
    for i, n in enumerate(["encr I->R", "integ I->R", "encr R->I", "integ R->I"]):
        print(f"   {n:10} = {child[i * 32:(i + 1) * 32].hex()[:32]}...")
