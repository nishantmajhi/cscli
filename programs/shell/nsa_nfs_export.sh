#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Lab 10: NFS server and client configuration
# Exports directories over NFS with per-network options (rw/ro, sync,
# root_squash), reloads the export table, and mounts the share on a client
# temporarily and permanently via /etc/fstab.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_nfs_export.sh [--apply] [export-dir] [client-network]   (default /srv/nfs/shared 192.168.1.0/24)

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

EXPORT=${1:-/srv/nfs/shared}
CLIENTS=${2:-192.168.1.0/24}

section "Server side"
run apt-get install -y nfs-kernel-server
run mkdir -p "$EXPORT" /srv/nfs/readonly
run chown nobody:nogroup "$EXPORT"
write_file /etc/exports <<EXP
# directory          client(options)
$EXPORT      $CLIENTS(rw,sync,no_subtree_check,root_squash)
/srv/nfs/readonly    *(ro,sync,no_subtree_check,all_squash)
EXP
cat <<'TXT'
  rw/ro        read-write or read-only
  sync         reply only after data is on disk (safer than async)
  root_squash  remote root is mapped to nobody (security)
TXT
run exportfs -ra         # re-read /etc/exports
run exportfs -v          # show active exports
run systemctl enable --now nfs-server
run ufw allow from "$CLIENTS" to any port nfs

section "Client side"
run apt-get install -y nfs-common
run showmount -e nfsserver
run mkdir -p /mnt/shared
run mount -t nfs nfsserver:"$EXPORT" /mnt/shared
echo "Permanent (/etc/fstab): nfsserver:$EXPORT  /mnt/shared  nfs  defaults,_netdev  0  0"
echo "Troubleshoot: rpcinfo -p nfsserver ; journalctl -u nfs-server ; 'access denied' = check /etc/exports client spec"
