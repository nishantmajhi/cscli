# Course: CSC331 Wireless Networking
# Unit 6: Mobile IP - IP packet delivery, agent discovery, tunneling and encapsulation
# Simulates a mobile node (MN) moving from its home network to a foreign
# network: agent advertisements, registration with the home agent (HA)
# through the foreign agent (FA), IP-in-IP encapsulation of packets from a
# correspondent node (CN) to the care-of address, decapsulation, triangular
# routing, and route optimization with a binding update.
# Run: python3 wn_mobile_ip_tunneling.py

import ipaddress

HOME_NET, FOREIGN_NET = ipaddress.ip_network("10.1.0.0/16"), ipaddress.ip_network("172.16.5.0/24")
HA, FA, CN = "10.1.0.1", "172.16.5.1", "203.0.113.9"
MN_HOME = "10.1.0.77"


def packet(src, dst, payload, proto="TCP"):
    return {"src": src, "dst": dst, "proto": proto, "payload": payload}


def encapsulate(inner, tunnel_src, tunnel_dst):
    return packet(tunnel_src, tunnel_dst, inner, proto="IP-in-IP(4)")


def show(label, p, indent="    "):
    print(f"{indent}{label}: [{p['src']} -> {p['dst']} {p['proto']}]")
    if isinstance(p["payload"], dict):
        show("inner", p["payload"], indent + "    ")


class HomeAgent:
    def __init__(self):
        self.bindings = {}                     # home address -> (care-of address, lifetime)

    def register(self, req):
        ok = ipaddress.ip_address(req["home"]) in HOME_NET and req["lifetime"] > 0
        if ok:
            self.bindings[req["home"]] = (req["coa"], req["lifetime"])
        return {"code": 0 if ok else 129, "lifetime": req["lifetime"] if ok else 0}

    def intercept(self, p):
        if p["dst"] in self.bindings:          # MN is away: tunnel to its care-of address
            return encapsulate(p, HA, self.bindings[p["dst"]][0])
        return p


if __name__ == "__main__":
    ha = HomeAgent()
    print("1. Agent discovery: FA broadcasts an ICMP router advertisement with a")
    print(f"   mobility extension: care-of address {FA}, lifetime 1800 s, flags R/F")
    print(f"   MN sees a prefix {FOREIGN_NET} that is not its home network {HOME_NET} -> it has moved")

    print("\n2. Registration (UDP port 434) MN -> FA -> HA:")
    req = {"home": MN_HOME, "ha": HA, "coa": FA, "lifetime": 1800, "id": 0x5A5A}
    print("   request:", req)
    rep = ha.register(req)
    print("   reply  :", rep, "-> binding table", ha.bindings)

    print("\n3. CN sends a packet to the MN's home address; HA intercepts and tunnels:")
    p = packet(CN, MN_HOME, "GET /index.html")
    show("original", p)
    t = ha.intercept(p)
    show("tunnelled", t)
    overhead = 20                               # extra outer IPv4 header
    print(f"   encapsulation adds {overhead} bytes; MTU 1500 leaves {1500 - overhead - 20} for inner payload")
    inner = t["payload"]
    print("   FA decapsulates and delivers locally:")
    show("delivered", inner)

    print("\n4. MN replies directly to CN (source = home address): triangular routing")
    show("reply", packet(MN_HOME, CN, "200 OK"))
    print("   path CN->HA->FA->MN is longer than MN->CN; ingress filtering may drop the reply")

    print("\n5. Route optimization: HA sends a binding update to CN, which tunnels directly:")
    cn_cache = {MN_HOME: ha.bindings[MN_HOME][0]}
    show("CN tunnels", encapsulate(packet(CN, MN_HOME, "next segment"), CN, cn_cache[MN_HOME]))

    print("\n6. MN returns home and deregisters (lifetime 0):")
    ha.bindings.pop(MN_HOME)
    show("no tunnel any more", ha.intercept(packet(CN, MN_HOME, "hello again")))
