#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.3 / Lab 6: Firewall configuration with nftables
# Writes a complete /etc/nftables.conf ruleset (inet filter table with input,
# forward and output chains, a set of blocked addresses, NAT table), checks
# it with nft -c and loads it. The ruleset syntax is printed in dry-run.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_firewall_nftables.sh [--apply] [lan-cidr] [wan-iface]   (default 192.168.1.0/24 eth0)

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

LAN=${1:-192.168.1.0/24}
WAN=${2:-eth0}

section "Ruleset"
write_file /etc/nftables.conf <<NFT
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
    set blocklist {
        type ipv4_addr
        flags interval
        elements = { 203.0.113.0/24, 198.51.100.7 }
    }

    chain input {
        type filter hook input priority 0; policy drop;
        iif "lo" accept
        ct state established,related accept
        ct state invalid drop
        ip saddr @blocklist drop
        ip protocol icmp icmp type echo-request limit rate 5/second accept
        ip6 nexthdr icmpv6 accept
        ip saddr $LAN tcp dport 22 ct state new limit rate 4/minute accept
        tcp dport { 80, 443 } accept
        log prefix "NFT-DROP: " limit rate 3/minute
    }

    chain forward {
        type filter hook forward priority 0; policy drop;
        ct state established,related accept
        ip saddr $LAN oifname "$WAN" accept
    }

    chain output {
        type filter hook output priority 0; policy accept;
    }
}

table ip nat {
    chain prerouting {
        type nat hook prerouting priority -100;
        iifname "$WAN" tcp dport 8080 dnat to 192.168.1.10:80
    }
    chain postrouting {
        type nat hook postrouting priority 100;
        ip saddr $LAN oifname "$WAN" masquerade
    }
}
NFT

section "Check, load, enable"
run nft -c -f /etc/nftables.conf      # -c: syntax check only
run nft -f /etc/nftables.conf
run systemctl enable --now nftables
run nft list ruleset

section "Changing rules at runtime"
run nft add element inet filter blocklist '{ 192.0.2.66 }'
run nft add rule inet filter input tcp dport 3306 ip saddr "$LAN" accept
run nft -a list chain inet filter input   # -a shows rule handles
run nft delete rule inet filter input handle 12
