# Course: CSC416 Network Security
# Unit 3: Web security and HTTPS - checking HTTP security headers and cookies
# Audits sample HTTP responses (embedded, no network) for HSTS,
# Content-Security-Policy, X-Content-Type-Options, X-Frame-Options,
# Referrer-Policy, cookie flags (Secure, HttpOnly, SameSite), plain-HTTP
# redirects and mixed content; prints a score and fixes for each site.
# Run: python3 netsec_https_security_headers.py

import re
from email.parser import HeaderParser

RESPONSES = {
    "https://bank.example.np/": """HTTP/1.1 200 OK
Strict-Transport-Security: max-age=63072000; includeSubDomains; preload
Content-Security-Policy: default-src 'self'; frame-ancestors 'none'
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Referrer-Policy: no-referrer
Set-Cookie: session=ab12; Secure; HttpOnly; SameSite=Strict

<html><script src="/app.js"></script></html>""",
    "https://college.example.np/": """HTTP/1.1 200 OK
Strict-Transport-Security: max-age=300
Set-Cookie: PHPSESSID=9f8e; path=/
Server: Apache/2.4.29 (Ubuntu)
X-Powered-By: PHP/5.6.40

<html><img src="http://cdn.example.np/logo.png"><script src="http://cdn.example.np/x.js"></script></html>""",
    "http://shop.example.np/": """HTTP/1.1 200 OK
Set-Cookie: cart=55; HttpOnly

<html><form action="http://shop.example.np/login" method="post"></form></html>""",
}


def audit(url, raw):
    head, _, body = raw.partition("\n\n")
    headers = HeaderParser().parsestr("\n".join(head.splitlines()[1:]))
    findings, score = [], 0
    if not url.startswith("https://"):
        findings.append("site served over plain HTTP: everything visible to the network")
    hsts = headers.get("Strict-Transport-Security", "")
    m = re.search(r"max-age=(\d+)", hsts)
    if m and int(m.group(1)) >= 15_552_000:
        score += 2
    else:
        findings.append("HSTS missing or max-age < 180 days (SSL-stripping possible)")
    checks = [("Content-Security-Policy", "no CSP: XSS has no second line of defence"),
              ("X-Content-Type-Options", "no nosniff: MIME confusion attacks"),
              ("X-Frame-Options", "no X-Frame-Options: clickjacking"),
              ("Referrer-Policy", "no Referrer-Policy: URLs leak to other sites")]
    for h, msg in checks:
        if headers.get(h):
            score += 1
        else:
            findings.append(msg)
    for cookie in headers.get_all("Set-Cookie") or []:
        name = cookie.split("=")[0]
        for flag in ("Secure", "HttpOnly", "SameSite"):
            if flag.lower() in cookie.lower():
                score += 1
            else:
                findings.append(f"cookie '{name}' lacks {flag}")
    for h in ("Server", "X-Powered-By"):
        if re.search(r"\d", headers.get(h, "")):
            findings.append(f"{h} reveals version '{headers[h]}'")
    if url.startswith("https://"):
        for res in re.findall(r'(?:src|action)="(http://[^"]+)"', body):
            findings.append(f"mixed content: {res}")
    return score, findings


if __name__ == "__main__":
    for url, raw in RESPONSES.items():
        score, findings = audit(url, raw)
        print(f"{url}  score {score}/9")
        for f in findings or ["no problems found"]:
            print("   -", f)
        print()
