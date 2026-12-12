#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.4: Network Configuration Basics - Network troubleshooting commands
# A layered (bottom-up) read-only diagnosis of a host: interfaces and
# addresses, default gateway, DNS resolution, TCP reachability of given
# host:port pairs, and listening services. Tools missing on the machine are
# skipped; /dev/tcp and /proc are used as fallbacks. Changes nothing.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_network_troubleshoot.sh [host:port ...]   (default 127.0.0.1:22 example.com:80)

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

TARGETS=("$@")
[ ${#TARGETS[@]} -eq 0 ] && TARGETS=(127.0.0.1:22 example.com:80)

section "Layer 1/2: interfaces"
for ifc in /sys/class/net/*; do
    n=$(basename "$ifc")
    printf '  %-10s state=%-8s mac=%s\n' "$n" "$(cat "$ifc/operstate" 2>/dev/null)" "$(cat "$ifc/address" 2>/dev/null)"
done

section "Layer 3: addresses and default gateway"
if have ip; then ip -br addr; ip route | grep default || echo "  NO DEFAULT ROUTE"
else
    hostname -I 2>/dev/null || true
    # /proc/net/route stores addresses as little-endian hex
    while read -r ifc dst gw _; do
        [ "$dst" = "00000000" ] || continue
        printf '  default gateway via %d.%d.%d.%d dev %s\n' \
            "0x${gw:6:2}" "0x${gw:4:2}" "0x${gw:2:2}" "0x${gw:0:2}" "$ifc"
    done < <(tail -n +2 /proc/net/route 2>/dev/null)
fi

section "Name resolution"
grep -E '^(nameserver|search)' /etc/resolv.conf 2>/dev/null || echo "  no resolv.conf"
for t in "${TARGETS[@]}"; do
    h=${t%:*}
    if getent hosts "$h" >/dev/null 2>&1; then
        echo "  $h -> $(getent hosts "$h" | awk '{print $1}' | head -n 1)"
    else
        echo "  $h -> DOES NOT RESOLVE (check DNS)"
    fi
done

section "Layer 4: TCP reachability (bash /dev/tcp, 3 s timeout)"
for t in "${TARGETS[@]}"; do
    h=${t%:*}; p=${t##*:}
    if timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null; then
        echo "  $h:$p  OPEN"
    else
        echo "  $h:$p  closed/filtered/unreachable"
    fi
done

section "Local listening TCP ports"
if have ss; then ss -tln
else
    # /proc/net/tcp: state 0A = LISTEN, local address is hex ip:port
    while read -r _ local _ state _; do
        if [ "$state" = "0A" ]; then printf '  port %d\n' "0x${local##*:}"; fi
    done < <(tail -q -n +2 /proc/net/tcp /proc/net/tcp6 2>/dev/null) | sort -u
fi

section "If something failed, next tools to use"
cat <<'TXT'
  ping / traceroute / mtr     path and packet loss
  dig +trace name             DNS delegation problems
  tcpdump -n -i eth0 port 80  see whether packets arrive at all
  iptables -L -n -v / nft list ruleset   is a firewall dropping them?
  curl -v http://host/        application layer
TXT
