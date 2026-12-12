#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.6: Server Administration Basics - System log analysis and monitoring
# Analyses an authentication log: failed SSH logins per IP and per user,
# successful logins and sudo use, and flags IPs above a threshold (candidates
# for blocking). With no log file given, a sample log is generated so the
# analysis always runs. Blocking commands are printed unless --apply.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_log_monitor.sh [--apply] [logfile] [threshold]   (default: sample log, 3)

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

LOG=${1:-}
THRESHOLD=${2:-3}

if [ -z "$LOG" ]; then
    LOG=$(mktemp)
    trap 'rm -f "$LOG"' EXIT
    cat > "$LOG" <<'SAMPLE'
Dec  5 10:01:12 srv sshd[1201]: Failed password for root from 203.0.113.5 port 52011 ssh2
Dec  5 10:01:15 srv sshd[1201]: Failed password for root from 203.0.113.5 port 52011 ssh2
Dec  5 10:01:19 srv sshd[1203]: Failed password for invalid user admin from 203.0.113.5 port 52020 ssh2
Dec  5 10:02:02 srv sshd[1210]: Accepted publickey for ram from 192.168.1.20 port 40112 ssh2
Dec  5 10:05:40 srv sshd[1222]: Failed password for sita from 192.168.1.33 port 41001 ssh2
Dec  5 10:05:51 srv sshd[1222]: Accepted password for sita from 192.168.1.33 port 41001 ssh2
Dec  5 10:07:13 srv sudo:      ram : TTY=pts/0 ; PWD=/home/ram ; USER=root ; COMMAND=/usr/bin/apt update
Dec  5 10:09:30 srv sshd[1250]: Failed password for invalid user test from 198.51.100.7 port 60000 ssh2
Dec  5 10:09:33 srv sshd[1250]: Failed password for invalid user oracle from 198.51.100.7 port 60004 ssh2
Dec  5 10:09:36 srv sshd[1250]: Failed password for invalid user guest from 198.51.100.7 port 60008 ssh2
Dec  5 10:09:39 srv sshd[1250]: Failed password for invalid user pi from 198.51.100.7 port 60012 ssh2
SAMPLE
    echo "(no log given: using a generated sample; real logs: /var/log/auth.log or /var/log/secure)"
fi
[ -r "$LOG" ] || { echo "cannot read $LOG" >&2; exit 1; }

section "Failed logins per source IP"
grep "Failed password" "$LOG" | grep -oE 'from [0-9.]+' | awk '{print $2}' | sort | uniq -c | sort -rn

section "Failed logins per user name"
grep "Failed password" "$LOG" | sed -E 's/.*for (invalid user )?([^ ]+) from.*/\2/' | sort | uniq -c | sort -rn

section "Successful logins"
grep "Accepted" "$LOG" | awk '{print $1, $2, $3, $9, "via", $7, "from", $11}'

section "sudo usage"
grep "sudo:" "$LOG" | sed -E 's/.*sudo: +([^ ]+) .*COMMAND=(.*)/\1 ran \2/' || true

section "IPs with at least $THRESHOLD failures"
OFFENDERS=$(grep "Failed password" "$LOG" | grep -oE 'from [0-9.]+' | awk '{print $2}' | sort | uniq -c |
    awk -v t="$THRESHOLD" '$1 >= t {print $2}')
if [ -z "$OFFENDERS" ]; then
    echo "none"
else
    for ip in $OFFENDERS; do
        echo "ALERT: $ip"
        run iptables -I INPUT -s "$ip" -p tcp --dport 22 -j DROP
    done
fi

section "Other useful log commands"
cat <<'TXT'
  journalctl -p err -b              errors since the last boot
  journalctl -u ssh --since "1 hour ago"
  tail -f /var/log/syslog           follow a log live
  logrotate -d /etc/logrotate.conf  test log rotation configuration
  Automatic blocking in production: fail2ban (jail.local: [sshd] enabled = true, maxretry = 3)
TXT
