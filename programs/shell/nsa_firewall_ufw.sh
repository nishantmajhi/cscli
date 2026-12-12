#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.3 / Lab 6: Firewall configuration with ufw (Uncomplicated Firewall)
# Ubuntu's front end to iptables/nftables: default policies, allowing
# services by name, port and source network, rate limiting SSH, deleting
# rules and enabling logging.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_firewall_ufw.sh [--apply] [lan-cidr]   (default 192.168.1.0/24)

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

section "Status (read-only)"
if [ "$(id -u)" -eq 0 ] && have ufw; then ufw status verbose; else echo "(needs root and ufw)"; fi

section "Policies"
run ufw default deny incoming
run ufw default allow outgoing

section "Rules"
run ufw allow from "$LAN" to any port 22 proto tcp   # SSH from the LAN only
run ufw limit 22/tcp                                  # >6 connections in 30 s are denied
run ufw allow http
run ufw allow https
run ufw allow 'Apache Full'                           # application profile (ufw app list)
run ufw allow from "$LAN" to any port 445             # Samba for the LAN
run ufw allow 60000:61000/udp                         # a port range (mosh)
run ufw deny from 203.0.113.0/24
run ufw logging medium

section "Enable and review"
run ufw --force enable
run ufw status numbered
run ufw delete 3                                      # delete by number
run ufw reload

section "Windows equivalent (PowerShell, for comparison)"
cat <<'TXT'
  New-NetFirewallRule -DisplayName "Allow HTTP" -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow
  netsh advfirewall firewall add rule name="Block Telnet" dir=in action=block protocol=TCP localport=23
  Get-NetFirewallProfile | Select Name, Enabled
TXT
