#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 5.3-5.9: Caching-only, primary and slave name servers, zone transfer, dynamic update, security
# Writes BIND named.conf.options for a caching-only resolver (recursion
# limited by ACL), a slave zone definition, a TSIG key for secure zone
# transfers and dynamic updates (nsupdate), and prints troubleshooting
# commands for each role.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_dns_server_roles.sh [--apply] [role] [domain] [master-ip]   (role: caching|slave|dynamic|all; default all lab.local 192.168.10.2)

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

ROLE=${1:-all}
DOMAIN=${2:-lab.local}
MASTER=${3:-192.168.10.2}

caching() {
    section "Caching-only name server (no zones of its own)"
    write_file /etc/bind/named.conf.options <<'CONF'
acl "trusted" { 127.0.0.1; 192.168.10.0/24; };

options {
    directory "/var/cache/bind";
    recursion yes;                       // resolve names for clients ...
    allow-query { trusted; };            // ... but only for our networks (no open resolver)
    allow-recursion { trusted; };
    allow-transfer { none; };            // security: no zone transfers by default
    forwarders { 8.8.8.8; 1.1.1.1; };    // optional: ask upstream resolvers first
    dnssec-validation auto;
    version "not disclosed";             // hide BIND version from attackers
    listen-on { any; };
    listen-on-v6 { any; };
};
CONF
    run named-checkconf
    run systemctl restart named
    echo "Test the cache: run 'dig @localhost example.com' twice; the second Query time is ~0 ms"
    run rndc dumpdb -cache
    run rndc flush
}

slave() {
    section "Slave (secondary) server for $DOMAIN, master $MASTER"
    write_file /etc/bind/named.conf.local <<CONF
zone "$DOMAIN" {
    type slave;
    masters { $MASTER key xfer-key; };   // pull zone via AXFR/IXFR, signed with TSIG
    file "/var/cache/bind/db.$DOMAIN";
};
CONF
    run rndc retransfer "$DOMAIN"
    echo "Master side must have: allow-transfer { key xfer-key; }; also-notify { <slave-ip>; };"
    echo "Zone transfer test: dig @$MASTER $DOMAIN AXFR   (refused for strangers = good)"
    echo "Slave updates only when the SOA serial on the master increases."
}

tsig_key() {
    section "TSIG key shared by master and slave (secures transfers and updates)"
    run tsig-keygen -a hmac-sha256 xfer-key
    write_file /etc/bind/keys.conf <<'KEY'
key "xfer-key" {
    algorithm hmac-sha256;
    secret "REPLACE-WITH-OUTPUT-OF-tsig-keygen";
};
KEY
}

dynamic() {
    section "Dynamic DNS updates (RFC 2136)"
    echo "On the master, in the zone statement:  update-policy { grant xfer-key zonesub ANY; };"
    cat <<NSU
  nsupdate -k /etc/bind/keys.conf <<'END'
  server $MASTER
  zone $DOMAIN
  update add laptop7.$DOMAIN. 300 IN A 192.168.10.77
  send
  END
NSU
    echo "DHCP servers use this to register client names automatically (ddns-update-style interim;)."
}

case $ROLE in
caching) caching ;;
slave) tsig_key; slave ;;
dynamic) tsig_key; dynamic ;;
*) caching; tsig_key; slave; dynamic ;;
esac

section "Troubleshooting"
cat <<'TXT'
  named-checkconf ; named-checkzone zone file   syntax errors
  journalctl -u named -f                        transfer/notify messages, "refused"
  dig +norecurse @server name                   is the answer authoritative (aa flag)?
  dig +trace name                               broken delegation / lame server
  rndc status ; rndc querylog on                server health / log every query
TXT
