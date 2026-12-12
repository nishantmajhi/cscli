#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.9: Administering a database server (MariaDB/MySQL)
# Secures a fresh MariaDB/MySQL install, creates a database and an
# application user with least privileges, shows grants, and makes and
# restores a logical backup with mysqldump; prints a nightly backup cron.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_mysql_admin.sh [--apply] [database] [user]   (default labdb labuser)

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

DB=${1:-labdb}
DBUSER=${2:-labuser}

# sql: run one SQL statement as the database root user (or print it)
sql() {
    if [ "$APPLY" -eq 1 ]; then
        printf '+ mysql -e "%s"\n' "$1"
        mysql -u root -e "$1"
    else
        printf '[dry-run] mysql -u root -e "%s"\n' "$1"
    fi
}

section "Install and secure"
run apt-get install -y mariadb-server
run systemctl enable --now mariadb
run mysql_secure_installation          # interactive: root password, remove test db/anonymous users

section "Database and least-privilege user"
sql "CREATE DATABASE IF NOT EXISTS $DB CHARACTER SET utf8mb4;"
sql "CREATE USER IF NOT EXISTS '$DBUSER'@'192.168.1.%' IDENTIFIED BY 'Str0ng.Pass';"
sql "GRANT SELECT, INSERT, UPDATE, DELETE ON $DB.* TO '$DBUSER'@'192.168.1.%';"
sql "FLUSH PRIVILEGES;"
sql "SHOW GRANTS FOR '$DBUSER'@'192.168.1.%';"
sql "SELECT user, host FROM mysql.user;"

section "Remote access"
echo "In /etc/mysql/mariadb.conf.d/50-server.cnf set:  bind-address = 0.0.0.0"
run ufw allow from 192.168.1.0/24 to any port 3306

section "Backup and restore"
run sh -c "mysqldump -u root --single-transaction --routines $DB | gzip > /backup/$DB-\$(date +%F).sql.gz"
run sh -c "gunzip < /backup/$DB-2026-01-01.sql.gz | mysql -u root $DB"
echo "Nightly cron: 15 1 * * * mysqldump --single-transaction $DB | gzip > /backup/$DB-\$(date +\\%F).sql.gz"

section "Health checks"
run mysqladmin -u root status
run mysqladmin -u root processlist
echo "Logs: journalctl -u mariadb ; /var/log/mysql/error.log"
