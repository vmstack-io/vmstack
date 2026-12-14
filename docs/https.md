# HTTPS with a reverse proxy

VMStack serves plain HTTP (port 3000 inside the container, published as 8080 on the host). In production, put a reverse proxy in front of it so students and teachers connect over HTTPS.

## Caddy (simplest)

Add Caddy to the same `docker-compose.yml`:

```yaml
  caddy:
    image: caddy:2
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile
      - caddy-data:/data
```

Add `caddy-data:` under `volumes:` at the bottom of the file, and create a `Caddyfile` next to it:

```
vmstack.yourschool.be {
    reverse_proxy vmstack:3000
}
```

Caddy gets a Let's Encrypt certificate automatically if the name is reachable from the internet. For an internal name only, use `tls internal` inside the block, or your school's own certificate.

Then:

1. Set `PORTAL_BASE_URL=https://vmstack.yourschool.be` in `.env`.
2. Remove the `ports:` section of the `vmstack` service, so the portal is no longer reachable over plain HTTP.
3. Run `sudo docker compose up -d`.

<!-- TODO Yves: check whether VMStack needs a trusted-proxy setting behind a reverse proxy -->
