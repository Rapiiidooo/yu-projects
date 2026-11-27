# Mycélium

**Le réseau Bittensor comme organisme vivant.** Deux scènes WebGL sur les vraies données
des 130 subnets (5 983 mineurs, 1 104 validateurs, liquidité TAO dTAO) :

- **Le métagraphe vivant** : chaque subnet en orbite autour du hub Root, particules
  d'émission TAO qui convergent, clic sur un nœud = fiche (prix, variations, liquidité,
  mineurs, sparkline 7 jours).
- **La forêt marchable** : un arbre par subnet, tronc = liquidité, canopée = mineurs,
  lucioles = validateurs, racines = alpha staké. ZQSD/WASD ou flèches pour marcher,
  bouton VR si casque détecté (WebXR).

Une seule page, zéro dépendance externe, zéro appel réseau : tout est inline
(Three.js minifié + données), donc ça tourne hors ligne et ça se dépose n'importe où.

## Lancer en local

```bash
python3 -m http.server 8000
# puis http://localhost:8000
```

(Un serveur est préférable à un double-clic : certains navigateurs limitent WebGL
sur `file://`.)

## Déployer

**GitHub Pages (recommandé, automatique)** : pousser sur `main`, le workflow
`.github/workflows/deploy.yml` publie à chaque push. URL :
`https://<compte>.github.io/<repo>/`. Sinon, activer
Settings → Pages → Source: GitHub Actions une seule fois.

**Une VM (nginx, 30 secondes)** :

```bash
scp -r mycelium/ user@vm:/tmp/mycelium
ssh user@vm "sudo mkdir -p /var/www/mycelium && sudo cp -r /tmp/mycelium/* /var/www/mycelium/ && sudo chown -R www-data: /var/www/mycelium"
```

nginx :

```nginx
server {
    listen 80;
    server_name ton-domaine.com;
    root /var/www/mycelium;
    index index.html;
    gzip on;
    gzip_types text/html image/png image/x-icon;
    location / { try_files $uri $uri/ =404; }
}
```

Puis `sudo certbot --nginx -d ton-domaine.com` pour le HTTPS (requis pour WebXR).

**Docker** : `docker build -t mycelium . && docker run -p 8080:80 mycelium`
(image nginx-alpine, ~10 Mo).

## Structure

```
index.html      # la page complète (styles, Three.js, scènes, données inline)
assets/         # logo, favicon, icônes PWA, og-image (générés par gen_assets.py)
deploy.sh       # déploiement VM en une commande (rsync + nginx + certbot)
.github/workflows/deploy.yml  # GitHub Pages à chaque push sur main
Dockerfile      # image nginx-alpine prête à tourner
```

## Données

Snapshot du 2026-11-27 : prix, liquidités et pools alpha par subnet (dTAO),
issus de taostats. Pour rafraîchir, régénérer `window.SUBNETS` depuis
l'API taostats et réinjecter le premier `<script>` de `index.html`.
