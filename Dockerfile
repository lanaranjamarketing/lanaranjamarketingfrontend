FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY pubspec.* ./
RUN flutter pub get
COPY . .
RUN flutter build web --release

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html

# Configuración Nginx con soporte SPA, sin caché para Flutter Web + proxy para /uploads/ sin bloqueos CORS
RUN printf 'server {\n\
    listen 80;\n\
    server_name _;\n\
    root /usr/share/nginx/html;\n\
    index index.html;\n\
\n\
    location ~* \.(html|js|json)$ {\n\
        add_header Cache-Control "no-store, no-cache, must-revalidate" always;\n\
        try_files $uri =404;\n\
    }\n\
\n\
    location /uploads/ {\n\
        proxy_pass https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/uploads/;\n\
        proxy_set_header Host nuevoproyecto-naranjabackend.tidwyf.easypanel.host;\n\
        proxy_ssl_server_name on;\n\
        add_header Access-Control-Allow-Origin "*" always;\n\
    }\n\
\n\
    location / {\n\
        try_files $uri $uri/ /index.html;\n\
    }\n\
}\n' > /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]