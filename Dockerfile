# Replaces Zeabur's zbpack static build: Vite build, dist/ served by Caddy on :8080.
# Caddyfile copied from the running image, minus Zeabur's proprietary `zeaburextension` directive.
FROM node:22-bookworm AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM caddy:2.11.2 AS caddy

FROM busybox:1.37-glibc
WORKDIR /usr/share/caddy
COPY --from=caddy /usr/bin/caddy /usr/bin/caddy
COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=build /src/dist/ /usr/share/caddy/
EXPOSE 8080
ENTRYPOINT ["caddy"]
CMD ["run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
