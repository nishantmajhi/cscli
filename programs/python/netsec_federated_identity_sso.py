# Course: CSC416 Network Security
# Unit 2: Federated identity management - single sign-on with signed tokens
# An identity provider (IdP) authenticates the user once and issues a
# signed assertion (a JWT built by hand: base64url header.payload, HS256
# signature). Service providers check signature, issuer, audience and
# expiry before trusting the identity claims. Shows tampering, wrong
# audience and expired-token cases.
# Run: python3 netsec_federated_identity_sso.py

import base64
import hashlib
import hmac
import json

IDP_KEY = hashlib.sha256(b"key shared by the IdP with registered service providers").digest()
NOW = 1_700_000_000


def b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def b64url_decode(s):
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


def issue_token(user, audience, roles, lifetime=300):
    header = {"alg": "HS256", "typ": "JWT"}
    payload = {"iss": "https://idp.campus.example", "sub": user, "aud": audience,
               "roles": roles, "iat": NOW, "exp": NOW + lifetime}
    signing_input = b64url(json.dumps(header).encode()) + "." + b64url(json.dumps(payload).encode())
    sig = hmac.new(IDP_KEY, signing_input.encode(), hashlib.sha256).digest()
    return signing_input + "." + b64url(sig)


def service_provider_accepts(token, my_audience, now):
    try:
        h, p, s = token.split(".")
    except ValueError:
        return False, "malformed token"
    expected = hmac.new(IDP_KEY, f"{h}.{p}".encode(), hashlib.sha256).digest()
    if not hmac.compare_digest(expected, b64url_decode(s)):
        return False, "bad signature (token was modified or not from our IdP)"
    claims = json.loads(b64url_decode(p))
    if json.loads(b64url_decode(h)).get("alg") != "HS256":
        return False, "unexpected algorithm"
    if claims["iss"] != "https://idp.campus.example":
        return False, "untrusted issuer"
    if claims["aud"] != my_audience:
        return False, f"token is for {claims['aud']}, not {my_audience}"
    if now > claims["exp"]:
        return False, "token expired"
    return True, f"welcome {claims['sub']} with roles {claims['roles']}"


if __name__ == "__main__":
    tok = issue_token("sita@campus.example", "library.campus.example", ["student"])
    print("IdP issued token:")
    for part, name in zip(tok.split("."), ("header", "payload", "signature")):
        shown = b64url_decode(part).decode() if name != "signature" else part
        print(f"   {name:9}: {shown}")
    print("\nService provider checks:")
    print("   library, now      :", service_provider_accepts(tok, "library.campus.example", NOW + 10))
    print("   exam portal       :", service_provider_accepts(tok, "exam.campus.example", NOW + 10))
    print("   library, 10 min   :", service_provider_accepts(tok, "library.campus.example", NOW + 600))
    h, p, s = tok.split(".")
    claims = json.loads(b64url_decode(p))
    claims["roles"] = ["admin"]                      # privilege escalation attempt
    forged = h + "." + b64url(json.dumps(claims).encode()) + "." + s
    print("   tampered roles    :", service_provider_accepts(forged, "library.campus.example", NOW + 10))
    print("\nThe user typed a password only at the IdP; each SP trusts the IdP's signature.")
