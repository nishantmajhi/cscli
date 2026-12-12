#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.10: Server Administration Basics - Shell programming fundamentals
# Variables, arguments, quoting, arithmetic, if/case, loops, functions,
# arrays, reading files, exit codes and traps, applied to small admin tasks.
# Read-only: changes nothing on the system.
# Run: bash nsa_shell_programming_basics.sh [name]
set -euo pipefail            # stop on errors, unset variables and failed pipes

# ---- variables and arguments ----
NAME=${1:-admin}             # first argument, default "admin"
echo "Script: $0, arguments: $#, hello $NAME"
TODAY=$(date +%F)            # command substitution
echo "Today is $TODAY; single quotes keep '\$TODAY' literal"

# ---- arithmetic ----
total_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
echo "Memory: $(( total_kb / 1024 )) MB"

# ---- if / test ----
if [ -r /etc/passwd ]; then
    echo "/etc/passwd is readable"
fi
if [[ $NAME == adm* ]]; then echo "'$NAME' starts with adm (pattern match with [[ ]])"; fi
if id root >/dev/null 2>&1; then echo "user root exists (exit code 0 = true)"; fi

# ---- case ----
os_id=$(. /etc/os-release 2>/dev/null && echo "${ID:-unknown}")
case $os_id in
    ubuntu|debian) echo "Debian family: use apt" ;;
    centos|rhel|rocky|fedora) echo "Red Hat family: use dnf/yum" ;;
    *) echo "Other distribution: $os_id" ;;
esac

# ---- functions with local variables and return codes ----
is_port_open() {
    local host=$1 port=$2
    timeout 2 bash -c "exec 3<>/dev/tcp/$host/$port" 2>/dev/null
}
for port in 22 80 443; do
    if is_port_open 127.0.0.1 "$port"; then state=open; else state=closed; fi
    printf 'port %-4s %s\n' "$port" "$state"
done

# ---- reading a file line by line ----
echo "Users with UID >= 1000:"
while IFS=: read -r user _ uid _ _ home shell; do
    if [ "$uid" -ge 1000 ] && [ "$uid" -lt 65534 ]; then
        echo "  $user ($home, $shell)"
    fi
done < /etc/passwd

# ---- arrays ----
services=(ssh cron rsyslog)
echo "Checking ${#services[@]} services:"
for s in "${services[@]}"; do
    if pgrep -x "${s}d" >/dev/null 2>&1 || pgrep -x "$s" >/dev/null 2>&1; then
        echo "  $s: running"
    else
        echo "  $s: not running"
    fi
done
declare -A owner=([/etc]=root [/tmp]=root)   # associative array
for d in "${!owner[@]}"; do echo "  expected owner of $d: ${owner[$d]}, actual: $(stat -c %U "$d")"; done

# ---- temporary files, traps and here-documents ----
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "cleaned up $tmp"' EXIT    # runs however the script ends
cat > "$tmp" <<REPORT
Report for $(hostname) on $TODAY
Disk usage of /: $(df -h / | awk 'NR==2 {print $5}')
REPORT
cat "$tmp"

# ---- exit status ----
grep -q nonexistent-user /etc/passwd || echo "grep returned $? style failure -> handled with ||"
exit 0
