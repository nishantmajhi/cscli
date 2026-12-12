# Course: CSC416 Network Security
# Unit 3: Transport Layer Security / HTTPS - inspecting a server certificate
# Decodes an X.509 certificate with a small hand-written DER (ASN.1)
# parser: subject, issuer, validity, key type, SAN, key usage, SHA-256
# fingerprint, and checks expiry and host-name match. Default is a dry run
# on an embedded self-signed certificate for "localhost" (no network).
# Run: python3 netsec_tls_certificate_inspector.py                 (embedded certificate)
#      python3 netsec_tls_certificate_inspector.py --file cert.pem
#      python3 netsec_tls_certificate_inspector.py --host HOST [--port 443]   (connects to HOST)

import argparse
import base64
import datetime
import hashlib
import ipaddress
import socket
import ssl

EMBEDDED_PEM = """-----BEGIN CERTIFICATE-----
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

OIDS = {"2.5.4.3": "CN", "2.5.4.6": "C", "2.5.4.7": "L", "2.5.4.8": "ST", "2.5.4.10": "O",
        "2.5.4.11": "OU", "1.2.840.113549.1.1.1": "rsaEncryption",
        "1.2.840.113549.1.1.11": "sha256WithRSAEncryption", "1.2.840.10045.2.1": "ecPublicKey",
        "1.2.840.10045.4.3.2": "ecdsa-with-SHA256", "1.2.840.10045.4.3.3": "ecdsa-with-SHA384",
        "1.2.840.10045.3.1.7": "P-256", "1.3.132.0.34": "P-384", "1.3.101.112": "Ed25519",
        "2.5.29.17": "subjectAltName", "2.5.29.15": "keyUsage", "2.5.29.37": "extKeyUsage",
        "2.5.29.19": "basicConstraints", "2.5.29.14": "subjectKeyIdentifier",
        "2.5.29.35": "authorityKeyIdentifier", "1.3.6.1.5.5.7.3.1": "serverAuth",
        "1.3.6.1.5.5.7.3.2": "clientAuth"}


def read_tlv(data, pos):
    """Return (tag, value_bytes, next_pos) for the DER element at pos."""
    tag = data[pos]
    length = data[pos + 1]
    pos += 2
    if length & 0x80:                          # long form: next n bytes hold the length
        n = length & 0x7F
        length = int.from_bytes(data[pos:pos + n], "big")
        pos += n
    return tag, data[pos:pos + length], pos + length


def children(value):
    out, pos = [], 0
    while pos < len(value):
        tag, v, pos = read_tlv(value, pos)
        out.append((tag, v))
    return out


def oid(v):
    first = v[0]
    parts, n = [first // 40, first % 40], 0
    for b in v[1:]:
        n = (n << 7) | (b & 0x7F)
        if not b & 0x80:
            parts.append(n)
            n = 0
    s = ".".join(map(str, parts))
    return OIDS.get(s, s)


def name(value):
    """Distinguished name: SEQUENCE OF SET OF SEQUENCE {oid, string}."""
    rdns = []
    for _, rdn in children(value):
        for _, atv in children(rdn):
            (_, o), (_, s) = children(atv)
            rdns.append(f"{oid(o)}={s.decode('utf-8', 'replace')}")
    return ", ".join(rdns)


def time(tag, v):
    s = v.decode()
    fmt = "%y%m%d%H%M%SZ" if tag == 0x17 else "%Y%m%d%H%M%SZ"   # UTCTime / GeneralizedTime
    return datetime.datetime.strptime(s, fmt).replace(tzinfo=datetime.timezone.utc)


def parse_certificate(der):
    (_, cert), = children(der)
    tbs, sig_alg, _sig = children(cert)
    fields = children(tbs[1])
    i = 0
    version = 1
    if fields[0][0] == 0xA0:                    # [0] EXPLICIT version
        version = children(fields[0][1])[0][1][0] + 1
        i = 1
    serial = int.from_bytes(fields[i][1], "big")
    info = {"version": version, "serial": f"{serial:x}",
            "signature": oid(children(fields[i + 1][1])[0][1]),
            "issuer": name(fields[i + 2][1]), "subject": name(fields[i + 4][1])}
    nb, na = children(fields[i + 3][1])
    info["not_before"], info["not_after"] = time(*nb), time(*na)
    spki_alg = children(children(fields[i + 5][1])[0][1])
    info["key"] = " ".join(oid(v) for t, v in spki_alg if t == 0x06)
    info["san"], info["ext"] = [], []
    for tag, v in fields[i + 6:]:
        if tag != 0xA3:                         # [3] EXPLICIT extensions
            continue
        for _, ext in children(children(v)[0][1]):
            parts = children(ext)
            ext_id = oid(parts[0][1])
            critical = len(parts) == 3 and parts[1][1] == b"\xff"
            body = parts[-1][1]
            if ext_id == "subjectAltName":
                for t, gn in children(children(body)[0][1]):
                    if t == 0x82:
                        info["san"].append(("DNS", gn.decode()))
                    elif t == 0x87:
                        info["san"].append(("IP", str(ipaddress.ip_address(gn))))
            elif ext_id == "extKeyUsage":
                info["ext"].append("extKeyUsage: " + ", ".join(
                    oid(v) for _, v in children(children(body)[0][1])))
            elif ext_id == "keyUsage":
                bits = children(body)[0][1]
                names = ["digitalSignature", "nonRepudiation", "keyEncipherment",
                         "dataEncipherment", "keyAgreement", "keyCertSign", "cRLSign"]
                val = bits[1] if len(bits) > 1 else 0
                info["ext"].append("keyUsage: " + ", ".join(
                    n for k, n in enumerate(names) if val & (0x80 >> k)))
            else:
                info["ext"].append(ext_id + (" (critical)" if critical else ""))
    return info


def host_matches(host, san):
    for kind, value in san:
        if kind == "IP" and host == value:
            return True
        if kind == "DNS":
            if value.startswith("*."):        # wildcard covers exactly one label
                if host.split(".", 1)[-1] == value[2:] and host.count(".") == value.count("."):
                    return True
            elif value.lower() == host.lower():
                return True
    return False


def report(der, host):
    info = parse_certificate(der)
    now = datetime.datetime.now(datetime.timezone.utc)
    print(f"Version          : v{info['version']}")
    print(f"Serial number    : {info['serial']}")
    print(f"Signature alg.   : {info['signature']}")
    print(f"Subject          : {info['subject']}")
    print(f"Issuer           : {info['issuer']}")
    print(f"Valid from       : {info['not_before']:%Y-%m-%d %H:%M} UTC")
    print(f"Valid until      : {info['not_after']:%Y-%m-%d %H:%M} UTC"
          f" ({(info['not_after'] - now).days} days left)")
    print(f"Public key       : {info['key']}")
    print(f"Subject alt names: {', '.join(f'{k}:{v}' for k, v in info['san']) or '-'}")
    for e in info["ext"]:
        print(f"Extension        : {e}")
    print(f"SHA-256 fingerprint: {hashlib.sha256(der).hexdigest().upper()}")
    print("\nChecks:")
    print(f"   currently valid      : {info['not_before'] <= now <= info['not_after']}")
    print(f"   self-signed          : {info['subject'] == info['issuer']}"
          " (a browser would not trust it without adding it)")
    print(f"   matches host {host!r}: {host_matches(host, info['san'])}")
    print(f"   matches host 'example.com': {host_matches('example.com', info['san'])}")


def fetch_live(host, port):
    ctx = ssl.create_default_context()
    try:
        with socket.create_connection((host, port), timeout=10) as sock:
            with ctx.wrap_socket(sock, server_hostname=host) as tls:
                print(f"Verified TLS connection: {tls.version()}, cipher {tls.cipher()[0]}")
                return tls.getpeercert(binary_form=True)
    except ssl.SSLCertVerificationError as e:
        print(f"Certificate verification FAILED: {e.verify_message}; fetching it anyway")
    ctx = ssl.create_default_context()
    ctx.check_hostname, ctx.verify_mode = False, ssl.CERT_NONE
    with socket.create_connection((host, port), timeout=10) as sock:
        with ctx.wrap_socket(sock, server_hostname=host) as tls:
            print(f"Unverified TLS connection: {tls.version()}, cipher {tls.cipher()[0]}")
            return tls.getpeercert(binary_form=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="Inspect an X.509 / TLS certificate")
    ap.add_argument("--file", help="PEM file to inspect")
    ap.add_argument("--host", help="connect to this TLS server (live mode)")
    ap.add_argument("--port", type=int, default=443)
    args = ap.parse_args()
    if args.host:
        print(f"LIVE mode: connecting to {args.host}:{args.port}")
        der, host = fetch_live(args.host, args.port), args.host
    else:
        pem = EMBEDDED_PEM
        if args.file:
            with open(args.file, encoding="ascii") as f:
                pem = f.read()
        print("Dry mode:", f"certificate from {args.file}" if args.file else
              "embedded self-signed certificate (no network used)")
        der, host = ssl.PEM_cert_to_DER_cert(pem), "localhost"
        assert base64.b64decode("".join(pem.strip().splitlines()[1:-1])) == der
    print()
    report(der, host)
