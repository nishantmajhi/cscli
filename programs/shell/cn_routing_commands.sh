#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 5: Static routing on a Linux host - route and ip route
# Displays the routing table and the route chosen for a destination
# (read-only). Commands that ADD or DELETE routes need root and change the
# system, so they are only printed unless --apply is given (as root).
# Run: bash cn_routing_commands.sh [--apply]   (default: show only, change nothing)
set -uo pipefail

APPLY=0
[ "${1:-}" = "--apply" ] && APPLY=1

show() {
    local note=$1; shift
    printf '\n# %s\n$ %s\n' "$note" "$*"
    if command -v "$1" >/dev/null 2>&1; then "$@" 2>&1 | head -n 15
    else echo "($1 is not installed here)"; fi
}

# change: print a command that modifies the system; run it only with --apply
change() {
    local note=$1; shift
    printf '\n# %s\n$ sudo %s\n' "$note" "$*"
    if [ $APPLY -eq 1 ]; then "$@"; else echo "  [dry-run: not executed]"; fi
}

echo "===== Viewing the routing table ====="
show "Routing table (iproute2). 'default via X' = default gateway" ip route show
show "Which route/interface would be used to reach 8.8.8.8?" ip route get 8.8.8.8
show "IPv6 routes" ip -6 route
show "Legacy view: Destination Gateway Genmask Flags Iface (U=up, G=gateway)" route -n

echo; echo "===== Adding and deleting static routes (lab example) ====="
change "Route the 192.168.20.0/24 LAN through router 192.168.1.254" \
    ip route add 192.168.20.0/24 via 192.168.1.254
change "Same with the legacy command" \
    route add -net 192.168.30.0 netmask 255.255.255.0 gw 192.168.1.254
change "Replace the default gateway" ip route replace default via 192.168.1.1
change "Delete the static route again" ip route del 192.168.20.0/24
change "Enable IP forwarding so this Linux box acts as a router" sysctl -w net.ipv4.ip_forward=1

cat <<'TXT'

----- Making routes permanent -----
  Ubuntu (netplan, /etc/netplan/01-net.yaml):
      routes:
        - to: 192.168.20.0/24
          via: 192.168.1.254
  then: sudo netplan apply
  Cisco router equivalent:  ip route 192.168.20.0 255.255.255.0 192.168.1.254
TXT
