# syntax=docker/dockerfile:1

# ---- Stage 1: build the Angular app ----
# Angular 20 requires Node >= 20.19, so we use Node 22 LTS
FROM node:22-alpine AS build
WORKDIR /src

# Install dependencies first so this layer is cached while package files don't change
COPY package.json package-lock.json ./
RUN npm ci

# Copy sources and build for production
COPY . .
RUN npm run build

# ---- Stage 2: serve the static files with Nginx ----
FROM nginx:1.27-alpine

# Nginx config provided by the project (serves /app, SPA fallback, gzip, cache headers)
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# Only the compiled app goes in the final image
COPY --from=build --chown=nginx:nginx /src/dist/olympic-games-starter/browser /app

# Run as non-root (the config writes pid/temp files to /tmp)
USER nginx

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
