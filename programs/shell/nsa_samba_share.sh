#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 7.1 / Lab 10: General Samba configuration (file sharing with Windows)
# Creates a public read-only share, a group share with write access and
# home directories in smb.conf, adds Samba users, validates with testparm and
# shows how Linux and Windows clients connect.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_samba_share.sh [--apply] [share-path] [group]   (default /srv/samba/projects staff)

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

SHARE=${1:-/srv/samba/projects}
GROUP=${2:-staff}

section "Install and prepare directories"
run apt-get install -y samba smbclient
run mkdir -p "$SHARE" /srv/samba/public
run groupadd -f "$GROUP"
run chgrp "$GROUP" "$SHARE"
run chmod 2770 "$SHARE"
run chmod 755 /srv/samba/public

section "smb.conf"
write_file /etc/samba/smb.conf <<CONF
[global]
   workgroup = LAB
   server string = Lab file server %v
   security = user
   map to guest = bad user
   hosts allow = 127. 192.168.1.
   log file = /var/log/samba/log.%m
   max log size = 1000

[homes]
   comment = Home directories
   browseable = no
   read only = no
   valid users = %S

[public]
   path = /srv/samba/public
   guest ok = yes
   read only = yes

[projects]
   path = $SHARE
   valid users = @$GROUP
   read only = no
   create mask = 0660
   directory mask = 2770
CONF

section "Samba users (separate password database from Linux)"
run smbpasswd -a ram
run usermod -aG "$GROUP" ram
run pdbedit -L

section "Validate and start"
run testparm -s
run systemctl restart smbd nmbd
run ufw allow samba

section "Clients and troubleshooting"
cat <<'TXT'
  smbclient -L //fileserver -U ram                 list shares
  smbclient //fileserver/projects -U ram           ftp-like shell
  sudo mount -t cifs //fileserver/projects /mnt -o username=ram,uid=$(id -u)
  Windows: \\fileserver\projects   or   net use Z: \\fileserver\projects /user:ram
  Problems: check testparm, /var/log/samba/, firewall (TCP 445), Linux permissions AND share rules
TXT
