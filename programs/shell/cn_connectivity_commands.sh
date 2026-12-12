#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 2/3: Basic networking commands - ping and traceroute
# Tests reachability with ping (ICMP echo) and shows the path with
# traceroute / tracepath. Defaults to the loopback address so it works
# offline; pass another host to test it.
# Run: bash cn_connectivity_commands.sh [host]   (default 127.0.0.1)
set -uo pipefail

TARGET=${1:-127.0.0.1}

show() {
    local note=$1; shift
    printf '\n# %s\n$ %s\n' "$note" "$*"
    if command -v "$1" >/dev/null 2>&1; then
        timeout 20 "$@" 2>&1 | head -n 25
    else
        echo "($1 is not installed here; on Ubuntu: sudo apt install iputils-ping traceroute)"
    fi
}

echo "Target: $TARGET"
show "Send 4 ICMP echo requests; look at ttl= and time= (round-trip time)" ping -c 4 "$TARGET"
show "Quiet mode: only the summary (packet loss %, min/avg/max RTT)" ping -c 3 -q "$TARGET"
show "Larger packets (-s bytes) and interval (-i seconds)" ping -c 2 -s 1000 -i 0.5 "$TARGET"
show "Ping the IPv6 loopback" ping -6 -c 2 ::1
show "List each router hop on the way (UDP probes, increasing TTL)" traceroute -n -m 10 "$TARGET"
show "tracepath: like traceroute, no root needed, also discovers path MTU" tracepath -n "$TARGET"

cat <<'TXT'

----- How to read the results -----
  * "Destination Host Unreachable": no route or ARP failed on the local network.
  * "Request timed out" / 100% loss: host down or a firewall drops ICMP.
  * In traceroute, "* * *" means a router did not answer that probe (often filtered).
  * Windows: ping -n 4 host   and   tracert host
TXT
