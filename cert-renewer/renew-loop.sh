#!/bin/sh
set -eu
while :; do
  if [ -f /certs/force-renew ] || ! openssl x509 -checkend 2592000 -noout -in /certs/site.crt >/dev/null 2>&1; then
    umask 077
    openssl req -new -x509 -sha256 -key /certs/site.key -out /certs/site.crt.new -days 365 -subj "/CN=$SITE_DOMAIN" -addext "subjectAltName=DNS:$SITE_DOMAIN,DNS:www.$SITE_DOMAIN"
    openssl x509 -noout -checkhost "$SITE_DOMAIN" -in /certs/site.crt.new
    cp /certs/site.crt /certs/site.crt.previous
    chmod 644 /certs/site.crt.new
    mv /certs/site.crt.new /certs/site.crt
    rm -f /certs/force-renew
    kill -HUP 1
    echo 'Certificate renewed; Nginx reload signalled.'
  else
    echo 'Certificate valid for more than 30 days.'
  fi
  sleep "${CHECK_INTERVAL:-43200}"
done
