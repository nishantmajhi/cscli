#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 8: Mail server basics - SMTP/POP/IMAP, relaying, mail domains, spam control
# Configures Postfix as the SMTP server for a mail domain (relay only for
# the LAN and authenticated users, no open relay), Dovecot for IMAP/POP3,
# simple spam controls (RBL, HELO checks, SpamAssassin) and DNS MX/SPF
# records; prints test and troubleshooting commands.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_mail_postfix.sh [--apply] [domain] [lan-cidr]   (default lab.local 192.168.1.0/24)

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

DOMAIN=${1:-lab.local}
LAN=${2:-192.168.1.0/24}

section "Protocols"
cat <<'TXT'
  SMTP  25/587  send and relay mail between servers (submission on 587 with auth)
  POP3  110/995 download and usually delete from server
  IMAP  143/993 keep mail on server, folders synced across devices
TXT

section "Install"
run apt-get install -y postfix dovecot-imapd dovecot-pop3d spamassassin spamc mailutils

section "Postfix main.cf settings"
for setting in \
    "myhostname = mail.$DOMAIN" \
    "mydomain = $DOMAIN" \
    "myorigin = \$mydomain" \
    "mydestination = \$myhostname, localhost.\$mydomain, localhost, \$mydomain" \
    "mynetworks = 127.0.0.0/8 $LAN" \
    "home_mailbox = Maildir/" \
    "smtpd_sasl_type = dovecot" \
    "smtpd_sasl_path = private/auth" \
    "smtpd_sasl_auth_enable = yes" \
    "smtpd_relay_restrictions = permit_mynetworks, permit_sasl_authenticated, reject_unauth_destination" \
    "smtpd_helo_required = yes" \
    "smtpd_recipient_restrictions = reject_invalid_helo_hostname, reject_unknown_sender_domain, reject_rbl_client zen.spamhaus.org" \
    "message_size_limit = 20480000"; do
    run postconf -e "$setting"
done
echo "(relay rule: only mynetworks or authenticated users may relay; everything else"
echo " is accepted only for our own domain -> not an open relay)"

section "Aliases and virtual addresses"
write_file /etc/aliases.lab-example <<'ALIAS'
postmaster: root
abuse:      root
info:       ram, sita
ALIAS
run newaliases

section "Dovecot (IMAP/POP3) and SASL for Postfix"
write_file /etc/dovecot/conf.d/99-lab.conf <<'DOVE'
protocols = imap pop3
mail_location = maildir:~/Maildir
disable_plaintext_auth = yes
service auth {
  unix_listener /var/spool/postfix/private/auth {
    mode = 0660
    user = postfix
    group = postfix
  }
}
DOVE

section "Spam filtering"
run systemctl enable --now spamassassin
echo "In master.cf: smtp inet n - y - - smtpd -o content_filter=spamassassin"

section "DNS records for the mail domain"
cat <<DNS
  $DOMAIN.        IN MX  10 mail.$DOMAIN.
  mail.$DOMAIN.   IN A   192.168.1.10
  $DOMAIN.        IN TXT "v=spf1 mx -all"
DNS

section "Restart and test"
run postfix check
run systemctl restart postfix dovecot
cat <<TXT
  echo "test body" | mail -s "test" ram@$DOMAIN
  telnet mail.$DOMAIN 25   then: EHLO client / MAIL FROM:<a@$DOMAIN> / RCPT TO:<ram@$DOMAIN> / DATA / . / QUIT
  mailq ; postqueue -f      view / flush the queue
  tail -f /var/log/mail.log status=sent / deferred / bounced
  Relay test from outside must give: 554 Relay access denied
TXT
