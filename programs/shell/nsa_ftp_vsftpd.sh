#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 7.3-7.5: FTP principles, anonymous FTP server and troubleshooting (vsftpd)
# Configures vsftpd for anonymous read-only downloads plus chrooted local
# users, passive-mode port range and the firewall, then prints how active vs
# passive FTP work and how to test and troubleshoot.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_ftp_vsftpd.sh [--apply]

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

section "FTP principles"
cat <<'TXT'
  Control connection: client -> server TCP 21 (commands USER, PASS, LIST, RETR, STOR)
  Active mode:  server connects back from port 20 to a client port (PORT command)
  Passive mode: client connects to a server port announced by PASV (firewall friendly)
  FTP sends passwords in clear text: prefer SFTP (ssh) or FTPS (ssl_enable=YES)
TXT

section "Install and anonymous area"
run apt-get install -y vsftpd ftp
run mkdir -p /srv/ftp/pub
run chown root:ftp /srv/ftp
run chmod 555 /srv/ftp             # anonymous root must not be writable
write_file /srv/ftp/pub/README.txt <<'TXT'
Welcome to the lab anonymous FTP server.
TXT

section "vsftpd.conf"
write_file /etc/vsftpd.conf <<'CONF'
listen=YES
listen_ipv6=NO
# anonymous downloads only
anonymous_enable=YES
anon_root=/srv/ftp
no_anon_password=YES
anon_upload_enable=NO
anon_mkdir_write_enable=NO
# local users, locked into their home directories
local_enable=YES
write_enable=YES
local_umask=022
chroot_local_user=YES
allow_writeable_chroot=YES
# passive mode
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
# logging and banner
xferlog_enable=YES
xferlog_file=/var/log/vsftpd.log
ftpd_banner=Lab FTP service - authorised use only
userlist_enable=YES
userlist_deny=YES
CONF
run systemctl restart vsftpd
run ufw allow 20:21/tcp
run ufw allow 40000:40100/tcp

section "Test and troubleshoot"
cat <<'TXT'
  ftp localhost   (Name: anonymous)  ->  ls, cd pub, get README.txt, bye
  curl ftp://localhost/pub/README.txt
  530 Login incorrect    -> user in /etc/ftpusers or vsftpd.user_list, wrong password
  500 OOPS: chroot       -> writable chroot dir (allow_writeable_chroot or chmod a-w)
  LIST hangs             -> passive ports blocked by the firewall
  log: tail -f /var/log/vsftpd.log
TXT
