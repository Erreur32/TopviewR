# Configuration

[Back to the README](../README.md)

## Login and password

The login lives in a `.env` file next to the compose file; the compose file only refers to it, so the password is never written in `docker-compose.yaml`.

```sh
# .env (never commit it, chmod 600)
BTOP_USER=admin
BTOP_PASS=change-me-at-least-12-chars   # openssl rand -base64 24
```

```yaml
# docker-compose.yaml
environment:
  BTOP_USER: ${BTOP_USER:-admin}
  BTOP_PASS: ${BTOP_PASS:?set BTOP_PASS in .env}
```

Docker Compose reads `.env` from the same folder by itself. Without `BTOP_PASS`, `docker compose up` refuses to start; with fewer than 12 characters, the container refuses to start. The browser then shows a standard login prompt (HTTP basic auth).

Legacy compose files that set `GOTTY_AUTH_USER` / `GOTTY_AUTH_PASS` directly in `environment:` keep working (see [migration](migration.md)).

## Variables

| Variable | Default | Purpose |
|---|---|---|
| `BTOP_TOOL` | `btop` | initial monitor: `btop`, `htop` or `nvtop` |
| `BTOP_RESTORE_LAST` | `true` | new sessions start on the last tool used; `false` always starts on `BTOP_TOOL` |
| `BTOP_UPDATE_CHECK` | `true` | one GitHub releases request at container start, shown in the footer and menus; `false` disables it |
| `BTOP_MENU` | `true` | bottom bar and Esc menu to switch tools; `false` starts `BTOP_TOOL` directly |
| `BTOP_USER` / `GOTTY_AUTH_USER` | `admin` | username |
| `BTOP_PASS` / `GOTTY_AUTH_PASS` | required | password (`BTOP_*` wins) |
| `BTOP_NO_AUTH=true` or `GOTTY_AUTH_ENABLED=false` | | disables auth (not recommended) |
| `BTOP_ALLOW_WEAK_PASS` | `false` | accepts fewer than 12 characters (tolerated with a warning for `GOTTY_AUTH_PASS`) |
| `BTOP_TLS` | `off` in the image, `auto` in the compose | `off`, `auto` (self-signed, generated in `/certs`), `on` (provide `/certs/cert.pem` and `key.pem`) |
| `BTOP_TLS_SAN` | | IPs and names added to the certificate, comma-separated |
| `BTOP_CERT_DIR` | `/certs` | certificate folder inside the container |
| `BTOP_PORT` | `7681` | port |
| `BTOP_BIND` | all | listen IP or interface |
| `BTOP_UID` / `BTOP_GID` | `10001` / group of `/dev/dri/renderD*` if mounted, else `10001` | monitor user (chosen to match no host account) and group (the render group gives GPU access) |
| `BTOP_MAX_CLIENTS` | `3` | concurrent sessions |
| `BTOP_TITLE` | `TopviewR @ <hostname>` | browser tab title |
| `BTOP_ICON` | `logo` | icon of the installed app and of the tab: `logo`, `btop`, `htop` or `nvtop` (see [Install as an app](usage.md#install-as-an-app-pwa)) |
| `BTOP_FONT_SIZE` | `16` | font size |
| `BTOP_THEME` | `dark` | `light` for a light background |
| `BTOP_AUTH_HEADER` | | auth done by a reverse proxy (`ttyd -H`), see [Security](security.md#remote-access) |
| `BTOP_DEBUG` | `false` | `true` adds ttyd's notices to the logs (each connection, startup config); by default only errors and warnings |
| `BTOP_ARGS`, `TTYD_EXTRA_ARGS` | | extra btop and ttyd options |

Compose-only variables, read by the compose files and not by the image:

| Variable | Default | Purpose |
|---|---|---|
| `BTOP_IMAGE` | `ghcr.io/erreur32/topviewr:latest` | image used by `docker-compose.yaml` and `docker-compose.amd-intel.yaml` (`docker-compose.nvidia.yaml` sets its own) |
| `BTOP_CONTAINER_NAME` | `BTOP` | container name (keep your old one when migrating) |

The compose files pass the variables listed in `.env.example`, plus `BTOP_TITLE` and `BTOP_ICON`. To use any other `BTOP_*` above, add it to the compose `environment:` block (or a `docker-compose.override.yml`).

## btop settings

`./config/btop.conf` is created on first start if missing (never overwritten). By default `use_fstab = false` and Docker's fake disks are filtered out, so the real host disks are shown. Settings changed in btop's own menu are saved there; htop and nvtop keep theirs in `./config/htop/` and `./config/nvtop/`.

The mounted config folder is chowned to UID 10001 so the monitor can save its settings.

## What btop sees (measured on 2026-11-04)

| View | `docker-compose.yaml` (hardened) | `docker-compose.legacy.yaml` (old compose) |
|---|---|---|
| CPU, memory, uptime | ✅ | ✅ |
| Host processes | ✅ (`pid: host`) | ✅ (`/proc` mounted) |
| Real host network | ✅ (`network_mode: host`) | ❌ only the container interface (172.17.x) |
| Host disks | ✅ via `/:/host:ro,rslave` | not checked |
| GPU | ✅ AMD and NVIDIA (see [GPU](gpu.md)) | not tested |
