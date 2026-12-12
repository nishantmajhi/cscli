# Course: CSC331 Wireless Networking
# Unit 6: IPv6 - network layer in the Internet (lab 6: IPv6 wireless networks)
# Builds IPv6 addresses the way a wireless host does with stateless address
# autoconfiguration (SLAAC): the modified EUI-64 interface ID from a MAC
# address, the link-local fe80:: address, global addresses from a router
# advertisement prefix, the solicited-node multicast address used by
# duplicate address detection, plus address compression and subnetting.
# Run: python3 wn_ipv6_addressing.py

import ipaddress


def eui64(mac):
    b = [int(x, 16) for x in mac.split(":")]
    b[0] ^= 0x02                                   # flip the universal/local bit
    full = b[:3] + [0xFF, 0xFE] + b[3:]
    return ":".join(f"{full[i] << 8 | full[i + 1]:x}" for i in range(0, 8, 2))


def slaac(prefix, mac):
    net = ipaddress.ip_network(prefix)
    iid = int(ipaddress.IPv6Address("::" + eui64(mac)))
    return ipaddress.IPv6Address(int(net.network_address) | iid)


def solicited_node(addr):
    low24 = int(addr) & 0xFFFFFF
    return ipaddress.IPv6Address(int(ipaddress.IPv6Address("ff02::1:ff00:0")) | low24)


if __name__ == "__main__":
    hosts = {"laptop (Wi-Fi)": "00:1a:2b:3c:4d:5e", "phone": "a4:83:e7:12:34:56",
             "sensor node": "02:00:00:00:00:01"}
    ra_prefix = "2001:db8:abcd:12::/64"             # advertised by the access router
    print(f"router advertisement prefix: {ra_prefix}\n")
    for name, mac in hosts.items():
        ll = slaac("fe80::/64", mac)
        gl = slaac(ra_prefix, mac)
        print(f"{name:15} MAC {mac}")
        print(f"   EUI-64 interface ID : {eui64(mac)}")
        print(f"   link-local          : {ll}")
        print(f"   global (SLAAC)      : {gl}")
        print(f"   solicited-node mcast: {solicited_node(gl)}  (DAD neighbour solicitation)")

    print("\naddress compression:")
    for a in ("2001:0db8:0000:0000:0000:ff00:0042:8329", "fe80:0000:0000:0000:0000:0000:0000:0001",
              "0000:0000:0000:0000:0000:0000:0000:0001"):
        x = ipaddress.IPv6Address(a)
        print(f"   {a} -> {x.compressed}   (exploded back: {x.exploded == a})")

    site = ipaddress.ip_network("2001:db8:abcd::/48")
    subnets = list(site.subnets(new_prefix=64))
    print(f"\n{site} gives {len(subnets)} /64 subnets, e.g.:")
    for s in subnets[:3]:
        print("  ", s, "- one per Wi-Fi SSID / VLAN")
    print("   each /64 holds 2^64 =", f"{2 ** 64:,}", "interface IDs")
    print("\nrandom (privacy) interface IDs (RFC 8981) avoid exposing the MAC in the address.")
