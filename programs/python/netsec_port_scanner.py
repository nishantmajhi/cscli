# Course: CSC416 Network Security
# Unit 7: Network endpoint security - a TCP connect port scanner (for your own host)
# Tries a TCP connection to each port and reports open / closed /
# filtered (timeout), with the usual service names. Scans 127.0.0.1 by
# default and REFUSES other hosts unless --allow-remote is given: only scan
# machines you own or are authorised to test. Starts its own listener on a
# free local port so the demo always finds one open port.
# Run: python3 netsec_port_scanner.py [--ports 20-1024] [--host 127.0.0.1] [--allow-remote]

import argparse
import errno
import socket
import time
from concurrent.futures import ThreadPoolExecutor

SERVICES = {21: "ftp", 22: "ssh", 23: "telnet", 25: "smtp", 53: "dns", 80: "http", 110: "pop3",
            135: "msrpc", 139: "netbios", 143: "imap", 443: "https", 445: "smb",
            3306: "mysql", 3389: "rdp", 5432: "postgresql", 8080: "http-alt"}


def scan_port(host, port, timeout=0.5):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(timeout)
        try:
            code = s.connect_ex((host, port))
        except OSError:
            return "filtered"
    if code == 0:
        return "open"                             # three-way handshake completed
    if code in (errno.ECONNREFUSED, 10061):       # RST received (10061 = Windows code)
        return "closed"
    return "filtered"                             # no answer: a firewall dropped the SYN


def parse_ports(spec):
    ports = set()
    for part in spec.split(","):
        a, _, b = part.partition("-")
        ports.update(range(int(a), int(b or a) + 1))
    return sorted(ports)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="TCP connect scanner (localhost by default)")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--ports", default="20-1024,3306,3389,5432,8080")
    ap.add_argument("--allow-remote", action="store_true",
                    help="permit scanning a host other than this machine (authorised tests only)")
    args = ap.parse_args()
    host = socket.gethostbyname(args.host)
    if not host.startswith("127.") and not args.allow_remote:
        raise SystemExit(f"Refusing to scan {args.host} ({host}): only localhost is allowed "
                         "without --allow-remote. Scanning other people's hosts can be illegal.")
    listener = socket.socket()                    # our own service so one port is open
    listener.bind(("127.0.0.1", 0))
    listener.listen()
    demo_port = listener.getsockname()[1]
    ports = parse_ports(args.ports)
    if host.startswith("127.") and demo_port not in ports:
        ports.append(demo_port)
    print(f"Scanning {host}: {len(ports)} ports (demo listener on {demo_port})")
    start = time.time()
    with ThreadPoolExecutor(max_workers=64) as pool:      # probe many ports at once
        results = dict(zip(ports, pool.map(lambda p: scan_port(host, p), ports)))
    listener.close()
    open_ports = [p for p, r in results.items() if r == "open"]
    for p in open_ports:
        print(f"   {p:5}/tcp open   {SERVICES.get(p, 'unknown')}"
              + ("   (this program's demo listener)" if p == demo_port else ""))
    print(f"{len(open_ports)} open, {sum(r == 'closed' for r in results.values())} closed,"
          f" {sum(r == 'filtered' for r in results.values())} filtered"
          f" in {time.time() - start:.1f} s")
    print("Defence: close unused services, firewall the rest, and watch for scans in the IDS.")
