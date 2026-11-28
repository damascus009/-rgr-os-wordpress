#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${SITE_DOMAIN:?Set SITE_DOMAIN to your local domain}"
[[ "$SITE_DOMAIN" =~ ^[a-z0-9-]+\.local$ ]] || exit 2
cert_dir=nginx-conf/certs
mkdir -p "$cert_dir"
if [[ "${1:-}" != --force ]] && openssl x509 -checkend 2592000 -noout -in "$cert_dir/site.crt" >/dev/null 2>&1; then
    echo 'Certificate valid for more than 30 days; renewal unnecessary.'
    exit 0
fi
umask 077
openssl req -x509 -newkey rsa:2048 -sha256 -nodes -days 365 \
    -subj "/CN=$SITE_DOMAIN" \
    -addext "subjectAltName=DNS:$SITE_DOMAIN,DNS:www.$SITE_DOMAIN" \
    -keyout "$cert_dir/site.key.new" -out "$cert_dir/site.crt.new" 2>/dev/null
openssl x509 -noout -checkhost "$SITE_DOMAIN" -in "$cert_dir/site.crt.new"
for ext in key crt; do
    [[ ! -e "$cert_dir/site.$ext" ]] || cp -p "$cert_dir/site.$ext" "$cert_dir/site.$ext.previous"
    mv "$cert_dir/site.$ext.new" "$cert_dir/site.$ext"
done
if docker compose ps --status running --services | grep -qx webserver-horobets; then
    docker compose exec -T webserver-horobets nginx -t
    docker compose exec -T webserver-horobets nginx -s reload
fi
echo 'Self-signed certificate renewed.'
