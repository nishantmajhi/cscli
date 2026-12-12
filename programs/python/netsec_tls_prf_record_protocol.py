# Course: CSC416 Network Security
# Unit 3: Transport Layer Security - key derivation and the record protocol
# Implements the TLS 1.2 PRF (P_SHA256, RFC 5246) to turn the pre-master
# secret and both randoms into the master secret and key block, then
# protects records with sequence-numbered HMAC-SHA256 (encrypt-then-MAC
# with a SHA-256 counter keystream standing in for AES). Shows that
# tampering, reordering and replay of records are detected.
# Run: python3 netsec_tls_prf_record_protocol.py

import hashlib
import hmac
import struct


def p_hash(secret, seed, length):
    """P_SHA256: HMAC(secret, A(1)+seed) || HMAC(secret, A(2)+seed) || ..."""
    out, a = b"", seed
    while len(out) < length:
        a = hmac.new(secret, a, hashlib.sha256).digest()
        out += hmac.new(secret, a + seed, hashlib.sha256).digest()
    return out[:length]


def prf(secret, label, seed, length):
    return p_hash(secret, label + seed, length)


def keystream(key, nonce, n):
    out, ctr = b"", 0
    while len(out) < n:
        out += hashlib.sha256(key + nonce + ctr.to_bytes(4, "big")).digest()
        ctr += 1
    return out[:n]


class RecordLayer:
    def __init__(self, enc_key, mac_key):
        self.enc_key, self.mac_key, self.seq = enc_key, mac_key, 0

    def protect(self, content_type, data):
        nonce = self.seq.to_bytes(8, "big")
        ct = bytes(a ^ b for a, b in zip(data, keystream(self.enc_key, nonce, len(data))))
        header = struct.pack(">BHH", content_type, 0x0303, len(ct))   # type, TLS 1.2, length
        tag = hmac.new(self.mac_key, nonce + header + ct, hashlib.sha256).digest()
        self.seq += 1
        return header + ct + tag

    def unprotect(self, record):
        header, ct, tag = record[:5], record[5:-32], record[-32:]
        nonce = self.seq.to_bytes(8, "big")       # receiver's own counter, never sent
        good = hmac.new(self.mac_key, nonce + header + ct, hashlib.sha256).digest()
        if not hmac.compare_digest(tag, good):
            return None                           # TLS sends a bad_record_mac alert
        self.seq += 1
        return bytes(a ^ b for a, b in zip(ct, keystream(self.enc_key, nonce, len(ct))))


if __name__ == "__main__":
    # Published TLS 1.2 PRF (SHA-256) test vector: check the first 20 output bytes
    out = prf(bytes.fromhex("9bbe436ba940f017b17652849a71db35"), b"test label",
              bytes.fromhex("a0ba9f936cda311827a6f796ffd5198c"), 100)
    print("PRF test vector:", "OK" if out[:20].hex() ==
          "e3f229ba727be17b8d122620557cd453c2aab21d" else "MISMATCH")
    client_random = bytes(range(32))
    server_random = bytes(range(32, 64))
    pre_master = hashlib.sha256(b"agreed by (EC)DHE in the handshake").digest()
    master = prf(pre_master, b"master secret", client_random + server_random, 48)
    block = prf(master, b"key expansion", server_random + client_random, 2 * 32 + 2 * 16)
    c_mac, s_mac, c_key, s_key = block[:32], block[32:64], block[64:80], block[80:96]
    print("master secret :", master.hex())
    print("client MAC key:", c_mac.hex()[:32] + "...")
    print("client enc key:", c_key.hex())
    verify = prf(master, b"client finished",
                 hashlib.sha256(b"all handshake messages").digest(), 12)
    print("Finished verify_data (12 bytes):", verify.hex())

    sender, receiver = RecordLayer(c_key, c_mac), RecordLayer(c_key, c_mac)
    recs = [sender.protect(23, m) for m in (b"GET /grades HTTP/1.1", b"Host: tu.example", b"")]
    print("\nRecord 0 on the wire:", recs[0].hex()[:60] + "...")
    print("Receiver decrypts record 0:", receiver.unprotect(recs[0]))
    bad = bytearray(recs[1])
    bad[7] ^= 0x01                                # flip one ciphertext bit
    print("Tampered record 1      :", receiver.unprotect(bytes(bad)), "(bad_record_mac)")
    print("Record 2 before 1      :", receiver.unprotect(recs[2]), "(reordering detected)")
    print("Genuine record 1       :", receiver.unprotect(recs[1]))
    print("Replay of record 1     :", receiver.unprotect(recs[1]), "(sequence number moved on)")
