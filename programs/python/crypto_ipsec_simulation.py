# Course: CSC327 Cryptography
# Unit 6: IP Security (IPSec) - AH and ESP, transport and tunnel modes
# Builds simplified packets with an Authentication Header (integrity only)
# and an Encapsulating Security Payload (encryption + integrity), shows
# what each mode protects, and the sliding-window anti-replay check.
# Run: python3 crypto_ipsec_simulation.py

import hashlib
import hmac


def keystream_xor(key, seq, data):
    """Stand-in for the ESP cipher (AES-CBC/GCM in real IPSec)."""
    ks = b""
    i = 0
    while len(ks) < len(data):
        ks += hashlib.sha256(key + seq.to_bytes(4, "big") + i.to_bytes(4, "big")).digest()
        i += 1
    return bytes(a ^ b for a, b in zip(data, ks))


def icv(key, data):
    """Integrity Check Value: HMAC-SHA256 truncated to 96 bits, like HMAC-SHA1-96."""
    return hmac.new(key, data, hashlib.sha256).digest()[:12]


class SecurityAssociation:
    def __init__(self, spi, enc_key, auth_key):
        self.spi, self.enc_key, self.auth_key = spi, enc_key, auth_key
        self.seq = 0


def ah_packet(sa, ip_header, payload):
    sa.seq += 1
    # AH authenticates the immutable IP header fields as well as the payload.
    ah = f"AH(spi={sa.spi},seq={sa.seq})".encode()
    return {"ip": ip_header, "ah": ah, "data": payload,
            "icv": icv(sa.auth_key, ip_header + ah + payload)}


def esp_packet(sa, ip_header, payload, tunnel=False, gateway_header=b""):
    sa.seq += 1
    inner = (ip_header + payload) if tunnel else payload   # tunnel hides the inner IP header
    outer_ip = gateway_header if tunnel else ip_header
    esp_hdr = f"ESP(spi={sa.spi},seq={sa.seq})".encode()
    enc = keystream_xor(sa.enc_key, sa.seq, inner + b"|trailer")
    return {"ip": outer_ip, "esp": esp_hdr, "seq": sa.seq, "enc": enc,
            "icv": icv(sa.auth_key, esp_hdr + enc)}


class ReplayWindow:
    """RFC 4303 style: accept a sequence number once, within the last W numbers."""

    def __init__(self, size=8):
        self.size, self.top, self.seen = size, 0, set()

    def check(self, seq):
        if seq <= self.top - self.size:
            return "drop (too old, left of window)"
        if seq in self.seen:
            return "drop (replay)"
        self.seen.add(seq)
        self.top = max(self.top, seq)
        self.seen = {s for s in self.seen if s > self.top - self.size}
        return "accept"


def main():
    sa = SecurityAssociation(0x1001, b"enc-key", b"auth-key")
    ip = b"[src=10.0.0.5 dst=10.0.1.9]"
    data = b"TCP: GET /payroll"

    p = ah_packet(sa, ip, data)
    print("AH transport mode:", p["ip"], p["ah"], p["data"], p["icv"].hex())
    ok = hmac.compare_digest(p["icv"], icv(sa.auth_key, p["ip"] + p["ah"] + p["data"]))
    print("  receiver ICV check:", ok, "(payload is visible: AH gives no confidentiality)")
    spoofed = b"[src=6.6.6.6 dst=10.0.1.9]"
    print("  spoofed source address passes?",
          hmac.compare_digest(p["icv"], icv(sa.auth_key, spoofed + p["ah"] + p["data"])))

    p = esp_packet(sa, ip, data)
    print("\nESP transport mode:", p["ip"], p["esp"], p["enc"].hex()[:32] + "...")
    print("  original IP header visible, payload encrypted")
    print("  decrypted:", keystream_xor(sa.enc_key, p["seq"], p["enc"]))

    gw = b"[src=gw-A dst=gw-B]"
    p = esp_packet(sa, ip, data, tunnel=True, gateway_header=gw)
    print("\nESP tunnel mode (VPN between gateways):", p["ip"], p["esp"])
    print("  eavesdropper sees only the gateways; inner header+data encrypted")
    print("  gateway B decrypts:", keystream_xor(sa.enc_key, p["seq"], p["enc"]))

    tampered = bytes([p["enc"][0] ^ 1]) + p["enc"][1:]
    print("  tampered packet ICV ok?", hmac.compare_digest(p["icv"], icv(sa.auth_key, p["esp"] + tampered)))

    print("\nAnti-replay window (size 8):")
    win = ReplayWindow(8)
    for seq in [1, 2, 3, 5, 4, 3, 12, 6, 2, 13]:
        print(f"  seq {seq:2}: {win.check(seq)}")


if __name__ == "__main__":
    main()
