#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.3 / Lab 6: Linux firewall configuration with iptables
# Builds a stateful host firewall: default DROP on INPUT, allow loopback,
# established traffic, SSH from the LAN only (rate limited), HTTP/HTTPS, ping;
# logs drops; adds a NAT/masquerade and port-forward example for a gateway,
# and saves the rules. Flushing remotely can lock you out: use a console.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_firewall_iptables.sh [--apply] [lan-cidr] [wan-iface]   (default 192.168.1.0/24 eth0)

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
IPT=iptables

section "Current rules (read-only, needs root)"
if [ "$(id -u)" -eq 0 ] && have iptables; then iptables -L -n -v --line-numbers | head -n 30; else
    echo "(not root or iptables missing: skipping listing)"; fi

section "1. Start clean and set default policies"
run $IPT -F                       # flush all rules
run $IPT -X                       # delete user chains
run $IPT -P INPUT DROP            # default: drop incoming
run $IPT -P FORWARD DROP
run $IPT -P OUTPUT ACCEPT

section "2. Basic allow rules (order matters: first match wins)"
run $IPT -A INPUT -i lo -j ACCEPT
run $IPT -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT   # replies to our traffic
run $IPT -A INPUT -m conntrack --ctstate INVALID -j DROP
run $IPT -A INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second -j ACCEPT

section "3. Services"
# SSH only from the LAN, at most 4 new connections per minute per source
run $IPT -A INPUT -p tcp -s "$LAN" --dport 22 -m conntrack --ctstate NEW -m recent --set --name SSH
run $IPT -A INPUT -p tcp -s "$LAN" --dport 22 -m conntrack --ctstate NEW -m recent --update --seconds 60 --hitcount 5 --name SSH -j DROP
run $IPT -A INPUT -p tcp -s "$LAN" --dport 22 -j ACCEPT
run $IPT -A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
run $IPT -A INPUT -p udp -s "$LAN" --dport 53 -j ACCEPT
run $IPT -A INPUT -s 203.0.113.0/24 -j DROP          # block a hostile network

section "4. Log what is dropped (view with: journalctl -k | grep IPT-DROP)"
run $IPT -A INPUT -m limit --limit 3/min -j LOG --log-prefix "IPT-DROP: "

section "5. Gateway: NAT for the LAN and a port forward"
run sysctl -w net.ipv4.ip_forward=1
run $IPT -t nat -A POSTROUTING -s "$LAN" -o "$WAN" -j MASQUERADE
run $IPT -A FORWARD -s "$LAN" -o "$WAN" -j ACCEPT
run $IPT -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
run $IPT -t nat -A PREROUTING -i "$WAN" -p tcp --dport 8080 -j DNAT --to-destination 192.168.1.10:80
run $IPT -A FORWARD -p tcp -d 192.168.1.10 --dport 80 -j ACCEPT

section "6. Save and verify"
run sh -c "iptables-save > /etc/iptables/rules.v4"   # restored at boot by iptables-persistent
run $IPT -L -n -v
run $IPT -t nat -L -n -v
echo "Delete a rule by number: iptables -D INPUT 5   Insert at top: iptables -I INPUT 1 ..."
