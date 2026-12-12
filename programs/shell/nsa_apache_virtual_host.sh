#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 6.1-6.3, 2.9: HTTP server configuration, virtual hosting and HTTP caching (Apache)
# Creates two name-based virtual hosts with their own document roots and
# logs, an IP/port-based host, password protection, cache headers with
# mod_expires and a mod_cache_disk example, then tests the configuration.
# Nginx equivalents are shown for comparison.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_apache_virtual_host.sh [--apply] [site1] [site2]   (default www.lab.local blog.lab.local)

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

SITE1=${1:-www.lab.local}
SITE2=${2:-blog.lab.local}

section "Install"
run apt-get install -y apache2 apache2-utils

for site in "$SITE1" "$SITE2"; do
    section "Name-based virtual host $site"
    run mkdir -p "/var/www/$site/public_html"
    write_file "/var/www/$site/public_html/index.html" <<HTML
<!DOCTYPE html><html><head><title>$site</title></head><body><h1>Welcome to $site</h1></body></html>
HTML
    write_file "/etc/apache2/sites-available/$site.conf" <<VHOST
<VirtualHost *:80>
    ServerName $site
    ServerAlias ${site%%.*}
    DocumentRoot /var/www/$site/public_html
    ErrorLog \${APACHE_LOG_DIR}/$site-error.log
    CustomLog \${APACHE_LOG_DIR}/$site-access.log combined
    <Directory /var/www/$site/public_html>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
VHOST
    run a2ensite "$site.conf"
done

section "Port-based virtual host and a protected area"
write_file /etc/apache2/sites-available/admin.conf <<'VHOST'
Listen 8081
<VirtualHost *:8081>
    DocumentRoot /var/www/admin
    <Location />
        AuthType Basic
        AuthName "Admins only"
        AuthUserFile /etc/apache2/.htpasswd
        Require valid-user
    </Location>
</VirtualHost>
VHOST
run htpasswd -cb /etc/apache2/.htpasswd admin 'S3cret!'
run a2ensite admin.conf

section "HTTP caching"
write_file /etc/apache2/conf-available/caching.conf <<'CACHE'
# browser caching: tell clients how long they may reuse files
<IfModule mod_expires.c>
    ExpiresActive On
    ExpiresByType image/png  "access plus 1 month"
    ExpiresByType text/css   "access plus 1 week"
    ExpiresByType text/html  "access plus 10 minutes"
</IfModule>
# server-side cache of generated responses
<IfModule mod_cache_disk.c>
    CacheEnable disk /
    CacheRoot /var/cache/apache2/mod_cache_disk
    CacheDefaultExpire 300
</IfModule>
CACHE
run a2enmod expires cache cache_disk headers
run a2enconf caching

section "Test and reload"
run apache2ctl configtest
run systemctl reload apache2
run apache2ctl -S                      # list virtual hosts
echo "Client test without DNS: curl -H 'Host: $SITE2' http://127.0.0.1/"
echo "Check cache headers:     curl -I http://$SITE1/   (look for Expires / Cache-Control / Age)"

section "Nginx equivalent server block"
cat <<NGINX
  server { listen 80; server_name $SITE1; root /var/www/$SITE1/public_html;
           location ~* \.(png|css)\$ { expires 7d; } }
NGINX
