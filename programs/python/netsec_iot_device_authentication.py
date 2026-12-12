# Course: CSC416 Network Security
# Unit 8: IoT security - lightweight device authentication
# Each sensor has a unique key derived from a factory master secret
# (K_dev = HMAC(master, device_id)); the gateway authenticates readings
# with a challenge or a monotonic counter plus a truncated HMAC, so it
# detects forged, replayed and cloned-device messages, and revokes devices.
# Run: python3 netsec_iot_device_authentication.py

import hashlib
import hmac
import json

MASTER = hashlib.sha256(b"factory master secret kept in the gateway HSM").digest()


def device_key(dev_id):
    return hmac.new(MASTER, dev_id.encode(), hashlib.sha256).digest()


class Sensor:
    def __init__(self, dev_id, key=None):
        self.id, self.key, self.counter = dev_id, key or device_key(dev_id), 0

    def report(self, reading):
        self.counter += 1
        body = json.dumps({"id": self.id, "ctr": self.counter, "temp": reading}, sort_keys=True)
        tag = hmac.new(self.key, body.encode(), hashlib.sha256).hexdigest()[:16]  # 64-bit tag
        return body, tag

    def answer(self, challenge):
        return hmac.new(self.key, challenge, hashlib.sha256).hexdigest()[:16]


class Gateway:
    def __init__(self):
        self.last_ctr, self.revoked = {}, set()

    def accept(self, body, tag):
        msg = json.loads(body)
        dev = msg["id"]
        if dev in self.revoked:
            return "reject: device revoked"
        good = hmac.new(device_key(dev), body.encode(), hashlib.sha256).hexdigest()[:16]
        if not hmac.compare_digest(tag, good):
            return "reject: bad MAC (forged or modified)"
        if msg["ctr"] <= self.last_ctr.get(dev, 0):
            return "reject: replayed / old counter"
        self.last_ctr[dev] = msg["ctr"]
        return f"accept temp={msg['temp']} C"


if __name__ == "__main__":
    gw, s1 = Gateway(), Sensor("sensor-001")
    print("Challenge-response at join time:")
    ch = b"nonce-5f2a"
    print("   sensor-001 proves key:", s1.answer(ch) == hmac.new(device_key("sensor-001"), ch,
                                                                 hashlib.sha256).hexdigest()[:16])
    print("\nSensor readings:")
    m1 = s1.report(24.5)
    print("   normal reading       :", gw.accept(*m1))
    m2 = s1.report(25.0)
    print("   next reading         :", gw.accept(*m2))
    print("   attacker replays #1  :", gw.accept(*m1))
    body, tag = s1.report(25.5)
    print("   value changed to 99  :", gw.accept(body.replace("25.5", "99"), tag))
    fake = Sensor("sensor-002", key=hashlib.sha256(b"guess").digest())
    print("   device without key   :", gw.accept(*fake.report(18.0)))
    gw.revoked.add("sensor-001")
    print("   after revocation     :", gw.accept(*s1.report(26.0)))
    print("\nPer-device keys: extracting one sensor's key does not expose the others.")
