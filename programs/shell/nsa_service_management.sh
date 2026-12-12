#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.3 / Lab 5: Boot process, startup services, xinetd and starting/stopping services
# Uses systemctl to query, start, stop, restart, enable and disable services,
# shows boot targets and the journal, and writes a small custom systemd unit
# and an xinetd service definition. Status queries run when systemd exists.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_service_management.sh [--apply] [service]   (default ssh)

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

SVC=${1:-ssh}

section "Boot process overview"
cat <<'TXT'
  BIOS/UEFI -> boot loader (GRUB2) -> kernel + initramfs -> systemd (PID 1)
  -> default target (multi-user.target = old runlevel 3, graphical.target = 5)
TXT
if have systemctl && [ -d /run/systemd/system ]; then
    systemctl get-default || true
    systemctl list-units --type=service --state=running --no-pager | head -n 10 || true
    systemctl status "$SVC" --no-pager 2>&1 | head -n 8 || true
    systemd-analyze 2>/dev/null || true
else
    echo "(systemd is not running here: status commands only printed)"
fi

section "Controlling a service"
run systemctl start "$SVC"
run systemctl stop "$SVC"
run systemctl restart "$SVC"
run systemctl reload "$SVC"          # re-read configuration without dropping clients
run systemctl enable "$SVC"          # start automatically at boot
run systemctl disable "$SVC"
run systemctl is-active "$SVC"
run systemctl is-enabled "$SVC"
run systemctl mask telnet.socket     # make it impossible to start
run journalctl -u "$SVC" --since today --no-pager
echo "Older SysV style: service $SVC restart   /   chkconfig $SVC on (CentOS 6)"

section "A custom service unit"
write_file /etc/systemd/system/labmonitor.service <<'UNIT'
[Unit]
Description=Lab disk space monitor
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/labmonitor.sh
Restart=on-failure
User=nobody

[Install]
WantedBy=multi-user.target
UNIT
run systemctl daemon-reload
run systemctl enable --now labmonitor.service

section "xinetd: a super-server starts small services on demand"
write_file /etc/xinetd.d/daytime-lab <<'XINETD'
service daytime
{
    disable     = no
    type        = INTERNAL
    id          = daytime-stream
    socket_type = stream
    protocol    = tcp
    user        = root
    wait        = no
    only_from   = 192.168.1.0/24
}
XINETD
run systemctl restart xinetd
echo "test: telnet localhost 13   (or: nc localhost 13)"
