# Migrating from big-bear-btop

[Back to the README](../README.md)

## Why the old image must go

Many homelab setups used `bigbeartechworld/big-bear-btop` to show btop in a browser tab. That image is gone:

- **It was removed from Docker Hub.** The repository returns 404 and the registry 401, so existing servers can no longer pull or update it, and container managers (Dockhand, Watchtower, Portainer...) report `[Registry] ... 401` errors.
- **It was built on [GoTTY](https://github.com/yudai/gotty)**, unmaintained since 2024.
- **It ran everything as root in a `privileged` container.** Anyone who could open the page could press `k` in btop and kill any process on the host (dockerd, sshd...).
- **It shipped an old btop** that was never updated.

## What changes

| | big-bear-btop | TopviewR |
|---|---|---|
| Image | `bigbeartechworld/big-bear-btop` (gone) | `ghcr.io/erreur32/topviewr` |
| Web terminal | GoTTY (unmaintained) | ttyd 1.7.7 |
| btop version | old, frozen | 1.4.8, updated automatically |
| btop runs as | root | UID 10001 (cannot signal host processes) |
| Password | optional | **required**, 12 characters minimum with `BTOP_PASS` |
| HTTPS | no | built in (`BTOP_TLS=auto` generates a self-signed certificate) |
| WebSocket origin check | no | yes (`ttyd -O`) |
| Max sessions | unlimited | 3 (`BTOP_MAX_CLIENTS`) |
| Recommended compose | `privileged`, `/proc`, `/sys`, `/dev` mounted | no `privileged`, `cap_drop: ALL` + 3 capabilities, read-only root |

What to expect when you switch:

- **Step 1 (drop-in)**: nothing changes for you except the image line. A `GOTTY_AUTH_PASS` shorter than 12 characters still works but logs a warning.
- **Step 2 (hardened compose)**: the URL becomes `https://`, your browser warns once about the self-signed certificate, and you need a new password of at least 12 characters in `.env`. Network stats become the host's real interfaces instead of the container's `172.17.x` one.
- Starting without any password is refused, unless you explicitly set `BTOP_NO_AUTH=true`.
- The mounted config folder is chowned to UID 10001 so btop can save its settings.

## Steps

First keep a copy of the old image if it is still cached:

```sh
docker image ls | grep big-bear && docker save bigbeartechworld/big-bear-btop -o big-bear-btop.tar
```

**Step 1: drop-in replacement** (nothing else changes). In your current compose file, only replace:

```yaml
image: ghcr.io/erreur32/topviewr:latest
```

then `docker compose up -d`. `GOTTY_*` variables keep working. See [`docker-compose.legacy.yaml`](../docker-compose.legacy.yaml).

**Step 2: switch to the hardened compose.** Copy `docker-compose.yaml` and `.env.example` next to the old one, fill in `.env` (`BTOP_CONTAINER_NAME` with your old container name, a new password, `BTOP_TLS_SAN`), move the old `.config/` folder to `config/`, then `docker compose up -d`. The URL becomes `https://`.

**Step 3:** re-enable automatic updates in your container manager.

**Rollback**: pin a previous dated tag (`image: ghcr.io/erreur32/topviewr:1.4.8-20261104`), or load the old image from the copy: `docker load -i big-bear-btop.tar`.

## Coming from btop-web

TopviewR was called **btop-web** up to v1.0.0. The old image `ghcr.io/erreur32/btop-web` still receives the same builds for now, so existing installs keep updating; switch your `image:` line to `ghcr.io/erreur32/topviewr` when you can. The old GitHub address redirects here.
