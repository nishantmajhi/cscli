# Course: CSC416 Network Security
# Unit 5: Internet mail architecture and e-mail formats (RFC 5322, MIME)
# Builds a multipart MIME message with the stdlib email package, shows the
# headers and base64 attachment encoding, traces the path MUA -> MSA ->
# MTA -> MDA through Received headers, and flags typical threats in the
# headers (spoofed From vs Return-Path, display-name tricks, risky attachments).
# Run: python3 netsec_email_mime_format.py

from email import message_from_string, policy
from email.message import EmailMessage

HOPS = [("mua.laptop", "msa.tu.example.np", "ESMTPSA (authenticated submission, port 587)"),
        ("msa.tu.example.np", "mx.campus.example.np", "ESMTPS (TLS between MTAs, port 25)"),
        ("mx.campus.example.np", "mda.campus.example.np", "LMTP (local delivery)")]

msg = EmailMessage()
# Each server PREPENDS a Received header, so the newest hop is at the top.
for n, (frm, by, how) in reversed(list(enumerate(HOPS, 1))):
    msg["Received"] = f"from {frm} by {by} with {how}; hop {n}"
msg["From"] = "Exam Section <exam@tu.example.np>"
msg["To"] = "student@campus.example.np"
msg["Subject"] = "Exam routine (Nepali: परीक्षा तालिका)"
msg["Message-ID"] = "<20240601.1234@mail.tu.example.np>"
msg.set_content("Dear student,\nThe exam routine is attached.\n")
msg.add_alternative("<p>Dear student,<br>The exam routine is attached.</p>", subtype="html")
msg.add_attachment(b"%PDF-1.4 sample routine", maintype="application", subtype="pdf",
                   filename="routine.pdf")

SUSPICIOUS = """Return-Path: <bounce@cheap-offers.example>
From: "TU Exam Section exam@tu.example.np" <notice@tu-exam-results.example>
To: student@campus.example.np
Subject: URGENT: verify your account
Content-Type: multipart/mixed; boundary="b"

--b
Content-Type: text/plain

Click http://tu-exam-results.example/login to see your result.
--b
Content-Type: application/octet-stream; name="result.pdf.exe"
Content-Disposition: attachment; filename="result.pdf.exe"

TVqQAAMAAAAEAAAA
--b--
"""


def threats(raw):
    m = message_from_string(raw, policy=policy.default)
    found = []
    frm = m["From"]
    addr = frm.addresses[0]
    if addr.domain not in (m["Return-Path"] or "") and m["Return-Path"]:
        found.append(f"Return-Path domain differs from From domain ({addr.domain})")
    if "@" in addr.display_name:
        found.append(f"display name contains an address: {addr.display_name!r}")
    for part in m.iter_attachments():
        name = part.get_filename() or ""
        if name.lower().endswith((".exe", ".js", ".scr", ".bat", ".vbs")):
            found.append(f"executable attachment disguised as {name!r}")
    body = m.get_body(preferencelist=("plain",)).get_content()
    if "http://" in body:
        found.append("plain-HTTP login link in body (phishing)")
    return found


if __name__ == "__main__":
    for i, part in enumerate(p for p in msg.walk() if p.is_multipart()):
        part.set_boundary(f"=====boundary{i}=====")     # fixed, so output is repeatable
    text = msg.as_string()
    print("Message structure:")
    for part in msg.walk():
        print(f"   {part.get_content_type():28} {part.get_filename() or ''}")
    print("\nTop of the raw message (headers are read bottom-up for the path):")
    for line in text.splitlines()[:16]:
        print("   " + line)
    print("\nThreat check of a suspicious incoming message:")
    for t in threats(SUSPICIOUS):
        print("   -", t)
