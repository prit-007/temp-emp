# ──────────────────────────────────────────────
# Flutter Web Production Build
# Usage: docker compose -f docker-compose.prod.yml build web
# ──────────────────────────────────────────────
FROM ghcr.io/cirruslabs/flutter:3.27.0 AS builder

ARG API_BASE_URL=http://localhost:8080/api/v1

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web \
    --release \
    --base-href / \
    --dart-define=API_BASE_URL=${API_BASE_URL}

# ──────────────────────────────────────────────
# Serve with nginx
# ──────────────────────────────────────────────
FROM nginx:1.25-alpine

COPY --from=builder /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
