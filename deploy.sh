#!/usr/bin/env bash
# One-command Mycelium deployment to an nginx VM.
# Usage: ./deploy.sh user@vm [--domain your-domain.com]
set -euo pipefail

DEST="${1:?Usage: ./deploy.sh user@vm [--domain your-domain.com]}"
DOMAIN="${3:-}"
ROOT="/var/www/mycelium"

echo "==> Syncing files to $DEST:$ROOT"
ssh "$DEST" "sudo mkdir -p $ROOT"
rsync -az --delete --exclude '.git*' \
  "$(dirname "$0")"/ "$DEST:/tmp/mycelium-rsync/"
ssh "$DEST" "sudo rsync -a --delete /tmp/mycelium-rsync/ $ROOT/ && sudo chown -R www-data:www-data $ROOT && rm -rf /tmp/mycelium-rsync"

echo "==> nginx config"
cat <<'NGINX' | ssh "$DEST" "sudo tee /etc/nginx/sites-available/mycelium >/dev/null"
server {
    listen 80;
    server_name _;
    root /var/www/mycelium;
    index index.html;
    gzip on;
    gzip_comp_level 6;
    gzip_types text/html text/css image/png image/x-icon image/svg+xml;
    add_header Cache-Control "public, max-age=3600";
    location / { try_files $uri $uri/ =404; }
}
NGINX
ssh "$DEST" "sudo ln -sf /etc/nginx/sites-available/mycelium /etc/nginx/sites-enabled/mycelium && sudo rm -f /etc/nginx/sites-enabled/default && sudo nginx -t && sudo systemctl reload nginx"

if [ -n "$DOMAIN" ]; then
  echo "==> HTTPS for $DOMAIN (certbot, interactive)"
  ssh "$DEST" "command -v certbot >/dev/null || sudo apt-get install -y certbot python3-certbot-nginx"
  ssh -t "$DEST" "sudo certbot --nginx -d $DOMAIN"
fi

echo "==> Done. Check: curl -I http://$(ssh "$DEST" 'hostname -I' | awk '{print $1}')"
