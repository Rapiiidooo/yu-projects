#!/usr/bin/env bash
# Déploiement Mycélium sur une VM nginx, en une commande.
# Usage: ./deploy.sh user@vm [--domain ton-domaine.com]
set -euo pipefail

DEST="${1:?Usage: ./deploy.sh user@vm [--domain ton-domaine.com]}"
DOMAIN="${3:-}"
ROOT="/var/www/mycelium"

echo "==> Synchronisation des fichiers vers $DEST:$ROOT"
ssh "$DEST" "sudo mkdir -p $ROOT"
rsync -az --delete --exclude '.git*' \
  "$(dirname "$0")"/ "$DEST:/tmp/mycelium-rsync/"
ssh "$DEST" "sudo rsync -a --delete /tmp/mycelium-rsync/ $ROOT/ && sudo chown -R www-data:www-data $ROOT && rm -rf /tmp/mycelium-rsync"

echo "==> Config nginx"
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
  echo "==> HTTPS pour $DOMAIN (certbot, interactif)"
  ssh "$DEST" "command -v certbot >/dev/null || sudo apt-get install -y certbot python3-certbot-nginx"
  ssh -t "$DEST" "sudo certbot --nginx -d $DOMAIN"
fi

echo "==> OK. Vérifie : curl -I http://$(ssh "$DEST" 'hostname -I' | awk '{print $1}')"
