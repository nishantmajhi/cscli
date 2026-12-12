#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.8: Open source network monitoring (Nagios-style checks)
# Runs Nagios-plugin-style checks that return OK/WARNING/CRITICAL with exit
# codes 0/1/2: disk usage, load average, memory, and TCP services given as
# host:port. Read-only, works without Nagios; the end shows how the same
# checks are defined in a Nagios configuration.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_service_monitor.sh [host:port ...]   (default 127.0.0.1:22 127.0.0.1:80)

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
[ ${#TARGETS[@]} -eq 0 ] && TARGETS=(127.0.0.1:22 127.0.0.1:80)
WORST=0

report() {   # report STATUS-CODE MESSAGE
    local names=(OK WARNING CRITICAL UNKNOWN)
    printf '  %-8s %s\n' "${names[$1]}" "$2"
    [ "$1" -gt "$WORST" ] && WORST=$1
    return 0
}

section "Disk usage (warn 80%, critical 90%)"
while read -r use mnt; do
    pct=${use%\%}
    if [ "$pct" -ge 90 ]; then report 2 "$mnt at $use"
    elif [ "$pct" -ge 80 ]; then report 1 "$mnt at $use"
    else report 0 "$mnt at $use"; fi
done < <(df -P -x tmpfs -x devtmpfs 2>/dev/null | awk 'NR>1 {print $5, $6}' | head -n 8)

section "Load average (per CPU: warn 1.0, critical 2.0)"
read -r l1 _ < /proc/loadavg
cpus=$(nproc)
per=$(awk -v l="$l1" -v c="$cpus" 'BEGIN {printf "%.2f", l / c}')
if awk -v p="$per" 'BEGIN {exit !(p >= 2)}'; then report 2 "load $l1 on $cpus CPUs ($per per CPU)"
elif awk -v p="$per" 'BEGIN {exit !(p >= 1)}'; then report 1 "load $l1 on $cpus CPUs ($per per CPU)"
else report 0 "load $l1 on $cpus CPUs ($per per CPU)"; fi

section "Memory (warn below 15% available, critical below 5%)"
total=$(awk '/^MemTotal/ {print $2}' /proc/meminfo)
avail=$(awk '/^MemAvailable/ {print $2}' /proc/meminfo)
pct=$(( avail * 100 / total ))
if [ "$pct" -lt 5 ]; then report 2 "$pct% memory available"
elif [ "$pct" -lt 15 ]; then report 1 "$pct% memory available"
else report 0 "$pct% memory available"; fi

section "TCP services"
for t in "${TARGETS[@]}"; do
    h=${t%:*}; p=${t##*:}
    start=$(date +%s%N)
    if timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null; then
        ms=$(( ($(date +%s%N) - start) / 1000000 ))
        report 0 "TCP $h:$p answered in ${ms} ms"
    else
        report 2 "TCP $h:$p not reachable"
    fi
done

section "Overall status"
names=(OK WARNING CRITICAL UNKNOWN)
echo "  ${names[$WORST]} (exit code $WORST, as Nagios expects)"

section "The same checks in Nagios (objects in /etc/nagios4/conf.d/lab.cfg)"
cat <<'CFG'
  define host    { use linux-server  host_name web1  address 192.168.1.20 }
  define service { use generic-service  host_name web1  service_description HTTP
                   check_command check_http }
  define service { use generic-service  host_name web1  service_description Disk
                   check_command check_nrpe!check_disk }
  Verify: nagios4 -v /etc/nagios4/nagios.cfg   then: systemctl reload nagios4
CFG
exit "$WORST"
