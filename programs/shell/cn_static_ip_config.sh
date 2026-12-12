#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 3: Static IP address setting on a Linux machine and testing
# Shows the current address, then the steps to assign a static address
# temporarily (ip addr) and permanently (netplan / NetworkManager nmcli).
# SAFE BY DEFAULT: system-changing commands are only printed; pass --apply
# (as root) to execute them.
# Run: bash cn_static_ip_config.sh [--apply] [interface] [address/prefix] [gateway]
#      e.g. bash cn_static_ip_config.sh eth0 192.168.1.50/24 192.168.1.1
set -uo pipefail

APPLY=0
if [ "${1:-}" = "--apply" ]; then APPLY=1; shift; fi
IFACE=${1:-eth0}
ADDR=${2:-192.168.1.50/24}
GW=${3:-192.168.1.1}

run() {
    printf '$ sudo %s\n' "$*"
    if [ $APPLY -eq 1 ]; then "$@"; else echo "  [dry-run: not executed]"; fi
}

echo "Interface: $IFACE  Address: $ADDR  Gateway: $GW  Mode: $([ $APPLY -eq 1 ] && echo APPLY || echo dry-run)"

echo; echo "== 1. Current configuration =="
ip -br addr show "$IFACE" 2>/dev/null || echo "(interface $IFACE not found here)"

echo; echo "== 2. Temporary static address (lost on reboot) =="
run ip addr flush dev "$IFACE"
run ip addr add "$ADDR" dev "$IFACE"
run ip link set "$IFACE" up
run ip route replace default via "$GW" dev "$IFACE"

echo; echo "== 3. Permanent: netplan (Ubuntu Server) =="
cat <<YAML
# /etc/netplan/01-static.yaml
network:
  version: 2
  ethernets:
    $IFACE:
      dhcp4: false
      addresses: [$ADDR]
      routes:
        - to: default
          via: $GW
      nameservers:
        addresses: [8.8.8.8, 1.1.1.1]
YAML
run netplan apply

echo; echo "== 3b. Permanent: NetworkManager (Ubuntu Desktop / CentOS) =="
run nmcli con mod "$IFACE" ipv4.method manual ipv4.addresses "$ADDR" ipv4.gateway "$GW" ipv4.dns 8.8.8.8
run nmcli con up "$IFACE"

echo; echo "== 4. Testing =="
echo "\$ ip addr show $IFACE        # address present?"
echo "\$ ping -c 3 $GW             # gateway reachable?"
echo "\$ ping -c 3 8.8.8.8          # Internet routing works?"
echo "\$ ping -c 3 example.com      # DNS works?"
echo
echo "Windows: netsh interface ip set address \"Ethernet\" static 192.168.1.50 255.255.255.0 192.168.1.1"
