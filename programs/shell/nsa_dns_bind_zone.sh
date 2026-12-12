#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 5.1-5.2: Name Server and Configuration - BIND zone file generation
# Generates a forward zone (SOA, NS, A, AAAA, MX, CNAME, TXT/SPF records and
# a delegated sub-zone) and the matching reverse (PTR) zone for a domain from a
# small host table. In dry-run the files are printed; --outdir DIR writes them
# to DIR without root (validated with named-checkzone if installed); --apply
# installs them under /etc/bind and reloads BIND.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_dns_bind_zone.sh [--apply | --outdir DIR] [domain] [network-prefix]   (default lab.local 192.168.10)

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

OUTDIR=""
if [ "${1:-}" = "--outdir" ]; then OUTDIR=${2:?--outdir needs a directory}; shift 2; fi
DOMAIN=${1:-lab.local}
NETP=${2:-192.168.10}
SERIAL=$(date +%Y%m%d)01              # YYYYMMDDnn: increase on every change!

# host table: name  last-octet  (aliases are added as CNAMEs below)
HOSTS="ns1 2
ns2 3
mail 10
www 20
ftp 21
srv1 30"

REV_ZONE=$(echo "$NETP" | awk -F. '{print $3"."$2"."$1}').in-addr.arpa

forward_zone() {
    cat <<SOA
\$TTL 86400
@   IN  SOA ns1.$DOMAIN. hostmaster.$DOMAIN. (
        $SERIAL ; serial
        3600       ; refresh (slaves check every hour)
        900        ; retry
        604800     ; expire (slaves stop answering after 1 week without master)
        300 )      ; negative caching TTL
    IN  NS  ns1.$DOMAIN.
    IN  NS  ns2.$DOMAIN.
    IN  MX  10 mail.$DOMAIN.
    IN  TXT "v=spf1 mx -all"
    IN  A   $NETP.20
SOA
    echo "$HOSTS" | while read -r name octet; do
        printf '%-6s IN  A     %s.%s\n' "$name" "$NETP" "$octet"
    done
    cat <<REST
www    IN  AAAA  2001:db8:10::20
web    IN  CNAME www
intranet IN CNAME srv1
; delegation of the sub-zone dev.$DOMAIN to its own name server (glue record)
dev        IN  NS  ns.dev.$DOMAIN.
ns.dev     IN  A   $NETP.40
REST
}

reverse_zone() {
    cat <<SOA
\$TTL 86400
@   IN  SOA ns1.$DOMAIN. hostmaster.$DOMAIN. (
        $SERIAL 3600 900 604800 300 )
    IN  NS  ns1.$DOMAIN.
    IN  NS  ns2.$DOMAIN.
SOA
    echo "$HOSTS" | while read -r name octet; do
        printf '%-4s IN  PTR  %s.%s.\n' "$octet" "$name" "$DOMAIN"
    done
}

if [ -n "$OUTDIR" ]; then
    mkdir -p "$OUTDIR"
    forward_zone > "$OUTDIR/db.$DOMAIN"
    reverse_zone > "$OUTDIR/db.$NETP"
    echo "wrote $OUTDIR/db.$DOMAIN and $OUTDIR/db.$NETP"
    if have named-checkzone; then
        named-checkzone "$DOMAIN" "$OUTDIR/db.$DOMAIN"
        named-checkzone "$REV_ZONE" "$OUTDIR/db.$NETP"
    else
        echo "(named-checkzone not installed: install bind9utils to validate)"
    fi
    exit 0
fi

section "Forward zone $DOMAIN"
forward_zone | write_file "/etc/bind/db.$DOMAIN"
section "Reverse zone $REV_ZONE"
reverse_zone | write_file "/etc/bind/db.$NETP"

section "Zone declarations"
write_file /etc/bind/named.conf.local <<CONF
zone "$DOMAIN" {
    type master;
    file "/etc/bind/db.$DOMAIN";
    allow-transfer { $NETP.3; };     // only the slave may copy the zone
    also-notify { $NETP.3; };
};
zone "$REV_ZONE" {
    type master;
    file "/etc/bind/db.$NETP";
    allow-transfer { $NETP.3; };
};
CONF

section "Validate and reload"
run named-checkconf
run named-checkzone "$DOMAIN" "/etc/bind/db.$DOMAIN"
run named-checkzone "$REV_ZONE" "/etc/bind/db.$NETP"
run rndc reload
echo "Test: dig @localhost www.$DOMAIN   dig @localhost -x $NETP.20   dig @localhost $DOMAIN MX"
