# Mycelium

**The Bittensor network as a living organism.** Two WebGL scenes built on the real data
of the 130 subnets (5,983 miners, 1,104 validators, TAO dTAO liquidity):

- **The living metagraph**: each subnet orbits the Root hub, TAO emission particles
  converge, click a node = info card (price, changes, liquidity, miners,
  7-day sparkline).
- **The walkable forest**: one tree per subnet, trunk = liquidity, canopy = miners,
  fireflies = validators, roots = staked alpha. WASD/ZQSD or arrow keys to walk,
  VR button when a headset is detected (WebXR).

A single page, zero external dependencies, zero network calls: everything is inline
(minified Three.js + data), so it works offline and can be hosted anywhere.

## Run locally

```bash
python3 -m http.server 8000
# then http://localhost:8000
```

(A server is preferable to double-clicking the file: some browsers restrict WebGL
on `file://`.)

## Deploy

**GitHub Pages (recommended, automatic)**: push to `mycelium-site`, the workflow
`.github/workflows/deploy.yml` publishes on every push. URL:
`https://<account>.github.io/<repo>/`. Otherwise, enable
Settings → Pages → Source: GitHub Actions once.

**A VM (nginx, 30 seconds)**:

```bash
scp -r mycelium/ user@vm:/tmp/mycelium
ssh user@vm "sudo mkdir -p /var/www/mycelium && sudo cp -r /tmp/mycelium/* /var/www/mycelium/ && sudo chown -R www-data: /var/www/mycelium"
```

nginx:

```nginx
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/mycelium;
    index index.html;
    gzip on;
    gzip_types text/html image/png image/x-icon;
    location / { try_files $uri $uri/ =404; }
}
```

Then `sudo certbot --nginx -d your-domain.com` for HTTPS (required for WebXR).

**Docker**: `docker build -t mycelium . && docker run -p 8080:80 mycelium`
(nginx-alpine image, ~10 MB).

## Structure

```
index.html      # the full page (styles, Three.js, scenes, inline data)
assets/         # logo, favicon, PWA icons, og-image
deploy.sh       # one-command VM deployment (rsync + nginx + certbot)
.github/workflows/deploy.yml  # GitHub Pages on every push to mycelium-site
Dockerfile      # ready-to-run nginx-alpine image
```

## Data

Snapshot from 2026-11-27: price, liquidity and alpha pools per subnet (dTAO),
from taostats. To refresh, regenerate `window.SUBNETS` from the taostats API
and re-inject the first `<script>` of `index.html`.
