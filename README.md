# TopviewR, btop, htop and nvtop in your browser

<div align="center">

<img src="assets/logo.svg" alt="TopviewR" width="160" height="160" />

[![Release](https://img.shields.io/github/v/release/Erreur32/TopviewR?style=for-the-badge&logo=github&logoColor=white&label=Release&color=111827)](https://github.com/Erreur32/TopviewR/releases)
[![Build](https://img.shields.io/github/actions/workflow/status/Erreur32/TopviewR/build.yml?branch=main&style=for-the-badge&logo=github&logoColor=white&label=Build&color=111827)](https://github.com/Erreur32/TopviewR/actions/workflows/build.yml)
[![Docker](https://img.shields.io/badge/Docker-ghcr.io-1f2937?style=for-the-badge&logo=docker&logoColor=38bdf8)](https://github.com/Erreur32/TopviewR/pkgs/container/topviewr)
![Arch](https://img.shields.io/badge/arch-amd64_|_arm64-111827?style=for-the-badge&logo=linux&logoColor=white)
[![btop](https://img.shields.io/badge/btop-1.4.8-111827?style=for-the-badge&logoColor=white)](https://github.com/aristocratos/btop)
[![htop](https://img.shields.io/badge/htop-3.5.3-111827?style=for-the-badge&logoColor=white)](https://github.com/htop-dev/htop)
[![nvtop](https://img.shields.io/badge/nvtop-3.3.2-111827?style=for-the-badge&logoColor=white)](https://github.com/Syllo/nvtop)
[![ttyd](https://img.shields.io/badge/ttyd-1.7.7-111827?style=for-the-badge&logoColor=white)](https://github.com/tsl0922/ttyd)
[![Alpine](https://img.shields.io/badge/Alpine-3.24-111827?style=for-the-badge&logo=alpinelinux&logoColor=0d597f)](https://alpinelinux.org/)
[![Trivy](https://img.shields.io/badge/Trivy-scanned-111827?style=for-the-badge&logo=aqua&logoColor=1904da)](https://github.com/aquasecurity/trivy)
[![License](https://img.shields.io/badge/License-Apache_2.0-111827?style=for-the-badge&color=111827&labelColor=111827&logoColor=white)](LICENSE)

**[btop](https://github.com/aristocratos/btop), [htop](https://github.com/htop-dev/htop) or [nvtop](https://github.com/Syllo/nvtop) in a browser tab, served by [ttyd](https://github.com/tsl0922/ttyd), hardened for LAN use. Drop-in replacement for the removed `big-bear-btop` image.**

[Quick start](#quick-start) | [Usage](docs/usage.md) | [Configuration](docs/configuration.md) | [GPU](docs/gpu.md) | [Security](docs/security.md) | [Migration](docs/migration.md) | [Development](docs/development.md) | [Changelog](CHANGELOG.md)

</div>

## Features

- **Three monitors in one image**: **btop 1.4.8** (default), **htop 3.5.3** and **nvtop 3.3.2**, switched in the page with **Alt+1/2/3**, a clickable bar or the **Esc** menu. The last tool used is remembered.
- **Safe by default**: the monitor runs non-root (it cannot kill host processes), password required (12 characters minimum), built-in HTTPS, WebSocket origin check, no shell reachable from the page, read-only container without `privileged`.
- **Small and maintained**: Alpine 3.24, about 15 MB to download; rebuilt every week with a Trivy scan, automatic PR on each new btop release.
- **Multi-arch** (`amd64`, `arm64`) and **GPU ready**: AMD and Intel with the default image, NVIDIA with the `:nvidia` variant.
- **Installable as an app** (PWA) from Chrome, Edge or Brave, with a choice of icon.
- **Drop-in compatible** with `big-bear-btop`: the old `GOTTY_AUTH_*` variables still work.

## Quick start

Requirements: a Linux host with Docker and Docker Compose v2.

1. Pick the compose file for your machine:

   | Machine | Compose file | Image |
   |---|---|---|
   | no GPU (or not needed) | [`docker-compose.yaml`](docker-compose.yaml) | `topviewr:latest` |
   | AMD or Intel GPU | [`docker-compose.amd-intel.yaml`](docker-compose.amd-intel.yaml) | `topviewr:latest` |
   | NVIDIA GPU | [`docker-compose.nvidia.yaml`](docker-compose.nvidia.yaml) | `topviewr:nvidia` ([NVIDIA Container Toolkit](docs/gpu.md#nvidia) needed) |

2. Fill in `.env` and start:

   ```sh
   cp .env.example .env
   # edit .env: BTOP_PASS (12 characters min., openssl rand -base64 24), BTOP_TLS_SAN (server IP and hostname)
   cp docker-compose.amd-intel.yaml docker-compose.yaml   # only for a GPU, or docker-compose.nvidia.yaml
   docker compose up -d
   ```

3. Open `https://<server-ip>:7681`. The browser warns once that the certificate is self-signed: accept the exception, then log in.

**Update**: `docker compose pull && docker compose up -d` (or let Watchtower, Dockhand... follow `latest`). The footer shows `↑ vX.Y.Z` when a new release is out. To pin a version or roll back, see [image tags](docs/development.md#image-tags).

**Coming from `big-bear-btop` or `btop-web`?** Change only the `image:` line to `ghcr.io/erreur32/topviewr:latest`, then follow the [migration guide](docs/migration.md) to move to the hardened compose.

## In the browser

```
 TopviewR v1.7.1 @ host   Alt+1 [ btop ]  Alt+2 htop   Alt+3 nvtop     ↑ v1.8.0  Esc: menu
```

Click a tool in the bar or press **Alt+1**, **Alt+2**, **Alt+3** to switch; **Esc** opens the menu (`x` closes the session). Details, PWA install and icons: [docs/usage.md](docs/usage.md).

## Main settings

Set in `.env` (full list in [docs/configuration.md](docs/configuration.md)):

| Variable | Default | Purpose |
|---|---|---|
| `BTOP_PASS` | required | password, 12 characters minimum |
| `BTOP_USER` | `admin` | username |
| `BTOP_TOOL` | `btop` | initial tool: `btop`, `htop` or `nvtop` |
| `BTOP_TLS` / `BTOP_TLS_SAN` | `auto` / empty | HTTPS mode (`off`, `auto`, `on`) and names or IPs for the certificate |
| `BTOP_PORT` / `BTOP_BIND` | `7681` / all | listen port and IP |
| `BTOP_UPDATE_CHECK` | `true` | one request to the GitHub releases API at start; `false` disables it |

## Security in short

The monitor runs as UID 10001 without `CAP_KILL`, ttyd checks the WebSocket origin, and the password never shows in `ps`. ttyd has **no brute-force protection**: never expose the port to the Internet; use a VPN or a reverse proxy with SSO (`BTOP_AUTH_HEADER`). Full model and known limits: [docs/security.md](docs/security.md). To report a vulnerability: [SECURITY.md](SECURITY.md).

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `docker compose up`: `set BTOP_PASS in .env` | `.env` missing or `BTOP_PASS` empty, next to the compose file |
| Container exits, logs say the password is too short | 12 characters minimum (`openssl rand -base64 24`) |
| Browser loops on the login prompt or shows `ERR_TOO_MANY_RETRIES` | often a password manager extension answering the basic auth prompt; try a private window |
| Certificate warning for a name or IP not in the certificate | add it to `BTOP_TLS_SAN`, delete `./certs/*.pem`, restart |
| `Unable to find group render` | remove `group_add: [render]`, the GID is detected by itself ([GPU](docs/gpu.md#group-ids-on-the-host)) |
| nvtop says no GPU | use a GPU compose file; check the `GPU` line of `docker logs <container>` |
| btop settings are not saved | the `./config` folder must be writable by root on the host (it is chowned to UID 10001 at start) |
| Network shows only `172.17.x` | old compose without `network_mode: host`, see [migration](docs/migration.md) |

## Built on

TopviewR only packages and hardens these projects; all the monitoring work is theirs. Thanks to their authors.

| Program | Version | License | Role |
|---|---|---|---|
| <img src="assets/apps/btop.svg" alt="" width="20" height="20" align="top" /> [btop](https://github.com/aristocratos/btop) by aristocratos | 1.4.8 | Apache-2.0 | default monitor, built from the [v1.4.8 tarball](https://github.com/aristocratos/btop/archive/refs/tags/v1.4.8.tar.gz) |
| <img src="assets/apps/htop.svg" alt="" width="20" height="20" align="top" /> [htop](https://github.com/htop-dev/htop) by the htop authors | 3.5.3 | GPL-2.0-or-later | process monitor, Alpine package ([aports](https://gitlab.alpinelinux.org/alpine/aports/-/tree/3.24-stable/main/htop), [upstream](https://github.com/htop-dev/htop/tree/3.5.3)) |
| <img src="assets/apps/nvtop.svg" alt="" width="20" height="20" align="top" /> [nvtop](https://github.com/Syllo/nvtop) by Maxime Schmitt | 3.3.2 | GPL-3.0-or-later | GPU monitor, built unmodified from the [3.3.2 tarball](https://github.com/Syllo/nvtop/archive/refs/tags/3.3.2.tar.gz) |
| [ttyd](https://github.com/tsl0922/ttyd) by Shuanglei Tao | 1.7.7 | MIT | web terminal, Alpine package ([upstream](https://github.com/tsl0922/ttyd/tree/1.7.7)) |
| [tmux](https://github.com/tmux/tmux) by Nicholas Marriott and contributors | 3.7c | ISC | locked-down switch layer, Alpine package |
| [Alpine Linux](https://alpinelinux.org), [tini](https://github.com/krallin/tini), [su-exec](https://github.com/ncopa/su-exec) | | own licenses | base image, init process, non-root launcher |

## License

TopviewR's own files (scripts, compose files, Dockerfiles, docs) are released under the [Apache License 2.0](LICENSE). The bundled programs above are unmodified and keep their own licenses; their texts are in the image under `/usr/local/share/licenses/` and in [`licenses/`](licenses/). The TopviewR logo in `assets/` is original; the btop, htop and nvtop logos in `assets/apps/` are copied unmodified from their repositories (btop `Img/icon.svg`, htop `htop.svg`, nvtop `desktop/nvtop.svg`) and stay under their projects' licenses. btop, htop, nvtop and ttyd are the names of their own projects.
