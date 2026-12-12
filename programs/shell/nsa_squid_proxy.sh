#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 6.4-6.7: Proxy caching server configuration, ACLs and authentication (Squid)
# Writes a squid.conf with a disk cache, ACLs for the LAN, office hours and
# blocked domains, basic (htpasswd/NCSA) proxy authentication, and a
# transparent-proxy redirect; validates it and shows troubleshooting steps.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_squid_proxy.sh [--apply] [lan-cidr] [port]   (default 192.168.1.0/24 3128)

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
PORT=${2:-3128}

section "Install"
run apt-get install -y squid apache2-utils

section "Blocked sites list"
write_file /etc/squid/blocked_sites.txt <<'LIST'
.facebook.com
.tiktok.com
.example-gambling.com
LIST

section "Proxy authentication users"
run htpasswd -cb /etc/squid/passwd ram 'Proxy.123'

section "squid.conf"
write_file /etc/squid/squid.conf <<CONF
http_port $PORT
# transparent mode on a second port (needs the iptables redirect below)
http_port 3129 intercept

# ---- caching ----
cache_mem 256 MB
maximum_object_size 50 MB
# 2000 MB on disk in 16 x 256 directories (squid.conf has no end-of-line comments)
cache_dir ufs /var/spool/squid 2000 16 256
refresh_pattern -i \\.(jpg|png|gif|css|js)\$ 1440 50% 10080
refresh_pattern . 0 20% 4320

# ---- authentication (basic, NCSA password file) ----
auth_param basic program /usr/lib/squid/basic_ncsa_auth /etc/squid/passwd
auth_param basic realm Lab Proxy
acl authenticated proxy_auth REQUIRED

# ---- ACL definitions ----
acl localnet src $LAN
acl blocked dstdomain "/etc/squid/blocked_sites.txt"
acl office_hours time MTWHF 09:00-17:00
acl SSL_ports port 443
acl Safe_ports port 80 443 21
acl CONNECT method CONNECT

# ---- access rules (first match wins) ----
http_access deny !Safe_ports
http_access deny CONNECT !SSL_ports
http_access deny blocked
http_access allow localnet authenticated office_hours
http_access allow localhost
http_access deny all

access_log /var/log/squid/access.log squid
visible_hostname proxy.lab.local
CONF

section "Validate and start"
run squid -k parse
run squid -z                         # create cache directories
run systemctl restart squid
run iptables -t nat -A PREROUTING -i eth1 -p tcp --dport 80 -j REDIRECT --to-port 3129

section "Testing and troubleshooting"
cat <<TXT
  curl -x http://proxy.lab.local:$PORT -U ram:Proxy.123 -I http://example.com/
     X-Cache: HIT from proxy.lab.local  -> served from cache
     407 Proxy Authentication Required   -> wrong/missing credentials
     403 Forbidden                       -> denied by an http_access rule
  tail -f /var/log/squid/access.log     TCP_HIT / TCP_MISS / TCP_DENIED
  squidclient mgr:info                  cache statistics
TXT
