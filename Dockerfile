# Mycelium: a static page served by nginx-alpine, ~10 MB.
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
COPY assets /usr/share/nginx/html/assets
RUN printf 'server {\n listen 80;\n root /usr/share/nginx/html;\n index index.html;\n gzip on;\n gzip_types text/html image/png image/x-icon;\n location / { try_files $uri $uri/ =404; }\n}\n' \
      > /etc/nginx/conf.d/default.conf \
 && chmod -R a+r /usr/share/nginx/html
EXPOSE 80
