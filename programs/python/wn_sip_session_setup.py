# Course: CSC331 Wireless Networking
# Unit 6: Mobile IP session initiation protocol (SIP)
# Builds and parses real SIP messages (REGISTER, INVITE with an SDP body,
# 100 Trying, 180 Ringing, 200 OK, ACK, BYE) between two mobile users via
# a proxy/registrar, prints the call flow, and shows how re-registration
# after moving to a new network (new IP) keeps the user reachable.
# Run: python3 wn_sip_session_setup.py

DOMAIN = "example.np"


def msg(start, headers, body=""):
    h = dict(headers)
    h["Content-Length"] = str(len(body))
    return start + "\r\n" + "".join(f"{k}: {v}\r\n" for k, v in h.items()) + "\r\n" + body


def parse(text):
    head, _, body = text.partition("\r\n\r\n")
    lines = head.split("\r\n")
    headers = dict(line.split(": ", 1) for line in lines[1:])
    return lines[0], headers, body


class Registrar:
    def __init__(self):
        self.location = {}

    def handle(self, text):
        start, h, body = parse(text)
        method = start.split()[0]
        if method == "REGISTER":
            aor = h["To"].strip("<>")
            self.location[aor] = h["Contact"].strip("<>")
            return msg("SIP/2.0 200 OK", [("Via", h["Via"]), ("To", h["To"]), ("From", h["From"]),
                                          ("Call-ID", h["Call-ID"]), ("CSeq", h["CSeq"]),
                                          ("Contact", h["Contact"]), ("Expires", "3600")])
        return None


def register(reg, user, ip, cseq):
    r = msg(f"REGISTER sip:{DOMAIN} SIP/2.0",
            [("Via", f"SIP/2.0/UDP {ip}:5060;branch=z9hG4bK{cseq:04d}"), ("Max-Forwards", "70"),
             ("To", f"<sip:{user}@{DOMAIN}>"), ("From", f"<sip:{user}@{DOMAIN}>;tag=r{cseq}"),
             ("Call-ID", f"reg-{user}@{ip}"), ("CSeq", f"{cseq} REGISTER"),
             ("Contact", f"<sip:{user}@{ip}:5060>")])
    reply = reg.handle(r)
    print(f"  {user} REGISTER from {ip} -> {parse(reply)[0]}; location now {reg.location}")


if __name__ == "__main__":
    reg = Registrar()
    print("Registration:")
    register(reg, "ram", "10.0.0.5", 1)
    register(reg, "sita", "192.168.1.20", 1)

    sdp = ("v=0\r\no=ram 2890844526 2890844526 IN IP4 10.0.0.5\r\ns=call\r\n"
           "c=IN IP4 10.0.0.5\r\nt=0 0\r\nm=audio 49170 RTP/AVP 0\r\na=rtpmap:0 PCMU/8000\r\n")
    invite = msg(f"INVITE sip:sita@{DOMAIN} SIP/2.0",
                 [("Via", "SIP/2.0/UDP 10.0.0.5:5060;branch=z9hG4bK7a1"), ("Max-Forwards", "70"),
                  ("To", f"<sip:sita@{DOMAIN}>"), ("From", f"<sip:ram@{DOMAIN}>;tag=1928"),
                  ("Call-ID", "a84b4c76e66710@10.0.0.5"), ("CSeq", "1 INVITE"),
                  ("Contact", "<sip:ram@10.0.0.5:5060>"), ("Content-Type", "application/sdp")], sdp)
    print("\nINVITE sent by ram:\n" + invite.replace("\r\n", "\n"))
    start, h, body = parse(invite)
    target = reg.location[start.split()[1]]
    print(f"proxy looks up sip:sita@{DOMAIN} -> forwards to {target}")
    media = [l for l in body.split("\r\n") if l.startswith(("c=", "m="))]
    print("callee learns caller media from SDP:", media)

    print("\ncall flow:")
    for src, dst, m in (("ram", "proxy", "INVITE (SDP offer)"), ("proxy", "ram", "100 Trying"),
                        ("proxy", "sita", "INVITE"), ("sita", "ram", "180 Ringing"),
                        ("sita", "ram", "200 OK (SDP answer, RTP port 3456)"), ("ram", "sita", "ACK"),
                        ("ram", "sita", "<== RTP audio both ways ==>"), ("sita", "ram", "BYE"),
                        ("ram", "sita", "200 OK")):
        print(f"  {src:>5} -> {dst:<5} {m}")

    print("\nsita moves from Wi-Fi to the cellular network and re-registers:")
    register(reg, "sita", "100.64.7.9", 2)
    print("new INVITEs now reach her new address - SIP gives personal mobility at the")
    print("application layer; an ongoing call is moved with a re-INVITE carrying the new IP.")
