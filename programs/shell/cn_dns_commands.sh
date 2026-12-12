#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 2/9: DNS lookup commands - nslookup, dig, host, getent
# Queries different record types (A, AAAA, MX, NS, TXT, PTR) and shows the
# resolver configuration. Uses example.com by default; offline machines
# will just show the resolver errors.
# Run: bash cn_dns_commands.sh [domain]   (default example.com)
set -uo pipefail

DOMAIN=${1:-example.com}

show() {
    local note=$1; shift
    printf '\n# %s\n$ %s\n' "$note" "$*"
    if command -v "$1" >/dev/null 2>&1; then timeout 10 "$@" 2>&1 | head -n 20
    else echo "($1 is not installed here; on Ubuntu: sudo apt install dnsutils)"; fi
}

echo "===== Resolver configuration ====="
printf '\n$ cat /etc/resolv.conf\n'; grep -v '^#' /etc/resolv.conf 2>/dev/null | head -n 5
printf '\n$ grep hosts /etc/nsswitch.conf\n'; grep '^hosts' /etc/nsswitch.conf 2>/dev/null
show "Resolve through the system resolver (uses /etc/hosts first)" getent hosts localhost

echo; echo "===== nslookup ====="
show "A record (IPv4 address)" nslookup "$DOMAIN"
show "Mail exchangers" nslookup -type=MX "$DOMAIN"
show "Ask a specific DNS server (8.8.8.8)" nslookup "$DOMAIN" 8.8.8.8

echo; echo "===== dig (detailed answers) ====="
show "Full answer: QUESTION, ANSWER, AUTHORITY sections and query time" dig "$DOMAIN"
show "Short form, AAAA record (IPv6)" dig +short AAAA "$DOMAIN"
show "Name servers responsible for the zone" dig +short NS "$DOMAIN"
show "Reverse lookup (PTR) of an address" dig +short -x 8.8.8.8
show "Iterative resolution from the root servers" dig +trace "$DOMAIN"

echo; echo "===== host ====="
show "Simple lookup of all common records" host -a "$DOMAIN"

cat <<'TXT'

----- Query types -----
  Recursive query: the resolver must return the final answer (client -> local DNS).
  Iterative query: the server returns a referral to another server (dig +trace shows it).
  Records: A, AAAA, CNAME, MX, NS, SOA, PTR, TXT.
TXT
