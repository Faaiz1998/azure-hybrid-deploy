#!/usr/bin/env bash
set -euo pipefail
sudo install -m 644 site.crt /etc/ssl/certs/site.crt
sudo install -m 600 site.key /etc/ssl/private/site.key
rm site.key
sudo tee /etc/nginx/conf.d/tls.conf >/dev/null <<'CONF'
server {
    listen 443 ssl;
    ssl_certificate     /etc/ssl/certs/site.crt;
    ssl_certificate_key /etc/ssl/private/site.key;
    ssl_protocols       TLSv1.2 TLSv1.3;
    root /var/www/html;
    index index.html;
}
CONF
sudo nginx -t
sudo systemctl reload nginx
