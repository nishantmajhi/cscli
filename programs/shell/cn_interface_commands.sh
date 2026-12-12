#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 2: Basic networking commands - interfaces, addresses and host names
# Annotated walkthrough of hostname, ip addr/link, ifconfig and ARP/neighbour
# tables. Only read-only commands are executed; a command missing on this
# machine is shown with an explanation instead of being run.
# Run: bash cn_interface_commands.sh
set -uo pipefail

# show: explain, print and (if the tool exists) run a read-only command
show() {
    local note=$1; shift
    printf '\n# %s\n$ %s\n' "$note" "$*"
    if command -v "$1" >/dev/null 2>&1; then
        "$@" 2>&1 | head -n 20
    else
        echo "($1 is not installed here; on Ubuntu: sudo apt install ${PKG:-net-tools iproute2})"
    fi
}

echo "===== Host identity ====="
show "Name of this machine" hostname
show "All IP addresses of this host" hostname -I
show "Fully qualified domain name" hostname -f

echo; echo "===== Interfaces (modern iproute2 'ip' command) ====="
show "Brief list of interfaces and their state (UP/DOWN)" ip -br link
show "IPv4/IPv6 addresses per interface (inet = IPv4, inet6 = IPv6)" ip addr show
show "Only IPv4 addresses" ip -4 addr
show "Packet/byte counters per interface" ip -s link

echo; echo "===== Interfaces (legacy net-tools 'ifconfig') ====="
show "Same information in the older format" ifconfig -a

echo; echo "===== Layer-2 neighbours (ARP cache: IP -> MAC) ====="
show "Neighbour table (iproute2)" ip neigh
show "ARP cache (net-tools)" arp -n

echo; echo "===== Reading the kernel directly ====="
printf '\n$ cat /proc/net/dev\n'
head -n 6 /proc/net/dev 2>/dev/null || echo "(not available)"

cat <<'TXT'

----- Windows equivalents -----
  ipconfig /all        addresses, MAC, DNS servers, DHCP lease
  ipconfig /release    release the DHCP address; /renew gets a new one
  arp -a               ARP cache
  hostname             computer name
TXT
