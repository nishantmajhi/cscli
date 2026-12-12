#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 4: Dynamic Host Configuration Protocol (DHCP) - scope, options, reservation, relay
# Generates an ISC dhcpd.conf with a scope (range), options (router, DNS,
# domain, lease time), a MAC-based reservation and a second relayed subnet;
# checks the syntax, starts the server, and prints relay and troubleshooting
# commands. Kea users get the equivalent JSON snippet.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_dhcp_server_config.sh [--apply] [iface] [network] [netmask]   (default eth1 192.168.10.0 255.255.255.0)

set -euo pipefail

# ---------------------------------------------------------------------------
# Safety helpers. By default nothing on the system is changed: every command
# is printed with a "[dry-run]" prefix and every config file is shown on the
# screen. Only with --apply (as root) are commands run and files written
# (an existing file is first backed up as FILE.bak.<timestamp>).
# ---------------------------------------------------------------------------
APPLY=0
ARGS=()
for arg in "$@"; do
    case $arg in
        --apply) APPLY=1 ;;
        -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) ARGS+=("$arg") ;;
    esac
done
set -- "${ARGS[@]+"${ARGS[@]}"}"

if [ "$APPLY" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
    echo "error: --apply must be run as root (sudo)" >&2
    exit 1
fi

# run CMD...: execute a system-changing command (or just print it)
run() {
    if [ "$APPLY" -eq 1 ]; then
        printf '+ %s\n' "$*"
        "$@"
    else
        printf '[dry-run] %s\n' "$*"
    fi
}

# write_file PATH: write stdin to PATH (or print it in dry-run mode)
write_file() {
    local path=$1 content
    content=$(cat)
    if [ "$APPLY" -eq 1 ]; then
        [ -e "$path" ] && cp -p "$path" "$path.bak.$(date +%Y%m%d%H%M%S)"
        mkdir -p "$(dirname "$path")"
        printf '%s\n' "$content" > "$path"
        echo "+ wrote $path"
    else
        printf '[dry-run] would write %s:\n' "$path"
        printf '%s\n' "$content" | sed 's/^/    | /'
    fi
}

# section TITLE: print a heading
section() { printf '\n==== %s ====\n' "$*"; }

# have CMD: true if CMD is installed
have() { command -v "$1" >/dev/null 2>&1; }

if [ "$APPLY" -eq 1 ]; then echo "MODE: APPLY (changes will be made)"; else echo "MODE: dry-run (no changes; use --apply as root to execute)"; fi

IFACE=${1:-eth1}
NET=${2:-192.168.10.0}
MASK=${3:-255.255.255.0}
PREFIX=${NET%.*}            # e.g. 192.168.10

section "DORA reminder"
echo "  Discover (broadcast) -> Offer -> Request -> Acknowledge; renewal at T1 = 50% of the lease"

section "Install"
run apt-get install -y isc-dhcp-server

section "Scope, options and reservation"
write_file /etc/dhcp/dhcpd.conf <<CONF
# global options
option domain-name "lab.local";
option domain-name-servers $PREFIX.2, 8.8.8.8;
default-lease-time 3600;          # 1 hour
max-lease-time 86400;             # 1 day
authoritative;                    # this is the official server for these subnets
log-facility local7;

# scope for the directly attached LAN
subnet $NET netmask $MASK {
    range $PREFIX.100 $PREFIX.200;
    option routers $PREFIX.1;
    option broadcast-address $PREFIX.255;
}

# reservation: the printer always gets the same address
host printer1 {
    hardware ethernet 00:1a:2b:3c:4d:5e;
    fixed-address $PREFIX.50;
}

# remote subnet reached through a DHCP relay agent on its router
subnet 192.168.20.0 netmask 255.255.255.0 {
    range 192.168.20.100 192.168.20.150;
    option routers 192.168.20.1;
}
CONF
write_file /etc/default/isc-dhcp-server <<DEF
INTERFACESv4="$IFACE"
DEF

section "Check and start"
run dhcpd -t -cf /etc/dhcp/dhcpd.conf        # syntax test
run systemctl restart isc-dhcp-server
run systemctl enable isc-dhcp-server

section "Relay agent on the router of 192.168.20.0/24"
run apt-get install -y isc-dhcp-relay
run dhcrelay -i eth2 "$PREFIX.2"
echo "  Cisco router: interface g0/1 ; ip helper-address $PREFIX.2"

section "Kea DHCPv4 equivalent (kea-dhcp4.conf fragment)"
cat <<KEA
  "subnet4": [ { "subnet": "$NET/24",
                 "pools": [ { "pool": "$PREFIX.100 - $PREFIX.200" } ],
                 "option-data": [ { "name": "routers", "data": "$PREFIX.1" } ],
                 "reservations": [ { "hw-address": "00:1a:2b:3c:4d:5e", "ip-address": "$PREFIX.50" } ] } ]
KEA

section "Troubleshooting"
cat <<'TXT'
  journalctl -u isc-dhcp-server -f          server log (DHCPDISCOVER/OFFER/REQUEST/ACK lines)
  cat /var/lib/dhcp/dhcpd.leases            current leases
  tcpdump -n -i eth1 port 67 or port 68     watch DORA on the wire
  client: dhclient -r eth0 && dhclient -v eth0   (Windows: ipconfig /release, /renew)
  "no free leases" = pool exhausted; no OFFER = wrong interface or firewall blocks UDP 67
TXT
