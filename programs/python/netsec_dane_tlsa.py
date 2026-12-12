# Course: CSC416 Network Security
# Unit 5: DNS-Based Authentication of Named Entities (DANE) - TLSA records
# A TLSA record "usage selector matching-type data" published (and
# DNSSEC-signed) at _25._tcp.mail.example.np pins the server certificate.
# Builds TLSA 3 0 1 (full cert, SHA-256) and 3 1 1 (public key, SHA-256)
# from an embedded certificate and checks presented certificates.
# Run: python3 netsec_dane_tlsa.py

import hashlib
import ssl

CERT_PEM = """-----BEGIN CERTIFICATE-----
MIIB6zCCAZGgAwIBAgIUOn1Kz9janJhq8v99qC1qKSaZWUUwCgYIKoZIzj0EAwIw
RTELMAkGA1UEBhMCTlAxIjAgBgNVBAoMGUNTSVQgTmV0d29yayBTZWN1cml0eSBM
YWIxEjAQBgNVBAMMCWxvY2FsaG9zdDAeFw0yNjEyMDgyMDAwNTRaFw0zNjEyMDUy
MDAwNTRaMEUxCzAJBgNVBAYTAk5QMSIwIAYDVQQKDBlDU0lUIE5ldHdvcmsgU2Vj
dXJpdHkgTGFiMRIwEAYDVQQDDAlsb2NhbGhvc3QwWTATBgcqhkjOPQIBBggqhkjO
PQMBBwNCAARot1lvW/mjxcaI9bzKe6R0bD5BAg9TNH3aqQJtcpkwfCLGJHa9krmp
V6M2H6kVMKxEf7T72dd2TNrB8REMx8OUo18wXTAaBgNVHREEEzARgglsb2NhbGhv
c3SHBH8AAAEwCwYDVR0PBAQDAgeAMBMGA1UdJQQMMAoGCCsGAQUFBwMBMB0GA1Ud
DgQWBBTas80gj2jZUC3P9/xyRzo1TM8mYTAKBggqhkjOPQQDAgNIADBFAiBbx+RJ
JKV8P6cx1xINZvIDwwvTfG4/dCk/Lbjz/mLsIAIhAK7AByTei2H6T3vYBJN59JW4
tWQSKe3eIXMa1eYOuTOC
-----END CERTIFICATE-----"""
USAGE = {0: "PKIX-TA", 1: "PKIX-EE", 2: "DANE-TA", 3: "DANE-EE"}


def der_elements(data, pos=0):
    """Yield (start, end) of each DER element in data[pos:] at one level."""
    while pos < len(data):
        length, hdr = data[pos + 1], 2
        if length & 0x80:
            n = length & 0x7F
            length, hdr = int.from_bytes(data[pos + 2:pos + 2 + n], "big"), 2 + n
        yield pos, pos + hdr + length, pos + hdr
        pos += hdr + length


def spki(der):
    """SubjectPublicKeyInfo: 7th field of tbsCertificate (with [0] version)."""
    (_, _, cert_body), = der_elements(der)
    (_, tbs_e, tbs_body), *_ = der_elements(der, cert_body)
    fields = list(der_elements(der[:tbs_e], tbs_body))
    s, e, _ = fields[6]
    return der[s:e]


def tlsa(der, usage, selector, mtype):
    data = der if selector == 0 else spki(der)
    digest = hashlib.sha256(data).hexdigest() if mtype == 1 else data.hex()
    return usage, selector, mtype, digest


def matches(record, presented_der):
    usage, selector, mtype, data = record
    return tlsa(presented_der, usage, selector, mtype)[3] == data


if __name__ == "__main__":
    der = ssl.PEM_cert_to_DER_cert(CERT_PEM)
    records = [tlsa(der, 3, 0, 1), tlsa(der, 3, 1, 1)]
    print("Published (DNSSEC-signed) TLSA records:")
    for u, s, m, d in records:
        print(f"   _25._tcp.mail.example.np. IN TLSA {u} {s} {m} {d}")
        print(f"      usage {USAGE[u]}, selector {'full cert' if s == 0 else 'SubjectPublicKeyInfo'},"
              f" matching SHA-256")
    print("\nSMTP client checks the certificate presented in STARTTLS:")
    print("   genuine certificate      :", [matches(r, der) for r in records])
    fake = bytearray(der)
    fake[-5] ^= 0xFF                      # attacker's certificate (different signature bytes)
    print("   altered certificate      :", [matches(r, bytes(fake)) for r in records])
    print("   (3 1 1 pins only the public key: the altered certificate still carries the")
    print("    genuine key, and without its private key nobody can finish the TLS handshake)")
    print("A self-signed certificate is fine with DANE-EE: trust comes from DNSSEC, not a CA.")
