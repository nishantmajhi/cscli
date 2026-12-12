# Course: CSC416 Network Security
# Unit 4: IEEE 802.11i (WPA2-PSK) - PMK, the 4-way handshake and MIC
# PMK = PBKDF2-HMAC-SHA1(passphrase, SSID, 4096, 32) (checked against the
# IEEE 802.11i test vector), PTK = PRF-512(PMK, "Pairwise key expansion",
# MACs || nonces), KCK/KEK/TK split, MIC over EAPOL message 2. Then an
# offline dictionary attack on a captured handshake - why weak
# passphrases break WPA2-PSK.
# Run: python3 netsec_wpa2_four_way_handshake.py

import hashlib
import hmac


def pmk(passphrase, ssid):
    return hashlib.pbkdf2_hmac("sha1", passphrase.encode(), ssid.encode(), 4096, 32)


def prf512(key, label, data):
    out = b""
    for i in range(4):
        out += hmac.new(key, label + b"\x00" + data + bytes([i]), hashlib.sha1).digest()
    return out[:64]


def ptk(pmk_, aa, spa, anonce, snonce):
    data = min(aa, spa) + max(aa, spa) + min(anonce, snonce) + max(anonce, snonce)
    return prf512(pmk_, b"Pairwise key expansion", data)


def mic(kck, eapol_frame):
    return hmac.new(kck, eapol_frame, hashlib.sha1).digest()[:16]


if __name__ == "__main__":
    test = pmk("password", "IEEE").hex()
    print("PBKDF2 test vector ('password', 'IEEE'):", test[:32] + "...",
          "OK" if test.startswith("f42c6fc52df0ebef9ebb4b90b38a5f90") else "MISMATCH")

    ssid, secret = "CSIT-Lab", "everest2024"
    ap_mac, sta_mac = bytes.fromhex("001122334455"), bytes.fromhex("66778899aabb")
    anonce = hashlib.sha256(b"AP nonce").digest()
    snonce = hashlib.sha256(b"station nonce").digest()
    print(f"\nSSID {ssid!r}, passphrase {secret!r}")
    k = ptk(pmk(secret, ssid), ap_mac, sta_mac, anonce, snonce)
    kck, kek, tk = k[:16], k[16:32], k[32:48]
    print("Message 1  AP -> STA : ANonce")
    print("Message 2  STA -> AP : SNonce + MIC(KCK)")
    msg2 = b"EAPOL-Key msg2" + snonce
    m2 = mic(kck, msg2)
    print("           MIC =", m2.hex())
    print("Message 3  AP -> STA : GTK encrypted with KEK + MIC")
    print("Message 4  STA -> AP : ACK + MIC; both install TK =", tk.hex())
    print("KCK =", kck.hex(), " KEK =", kek.hex())

    print("\nOffline dictionary attack on the captured handshake (no AP contact needed):")
    wordlist = ["password", "nepal123", "kathmandu", "himalaya", "everest2024", "sagarmatha"]
    for guess in wordlist:
        kg = ptk(pmk(guess, ssid), ap_mac, sta_mac, anonce, snonce)
        hit = hmac.compare_digest(mic(kg[:16], msg2), m2)
        print(f"   try {guess:12} -> {'MATCH: passphrase found!' if hit else 'no'}")
        if hit:
            break
    print("Each guess costs 4096 HMAC-SHA1 rounds; a long random passphrase defeats this.")
