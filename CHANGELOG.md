# Changelog

All notable changes to TopviewR (named btop-web up to 1.0.0) are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
TopviewR has its own version; the btop version it ships is listed in each entry.

## [Unreleased]

### CI

- **Fewer image updates**: a merge to `main` no longer publishes the images, so a documentation change does not announce an update any more. They are published on version tags, on the Monday rebuild and by hand.
- **`latest` moves last**: the image tags are set only when both variants are built, tested and pushed, and `latest` only after the GitHub release exists. A failed build no longer leaves a half-published version, and a pre-release never becomes `latest`.
- **Version images never change**: running a release build again keeps the `vX.Y.Z` image already published, and `latest` only moves for the newest release. The Monday rebuild now starts from the newest release instead of `main`, so `latest` never contains unreleased code.
- **`latest` on a release**: the `:nvidia` build of a version tag also wrote the `latest` tag and could replace the Alpine image until the next build of `main`. Each variant now only updates its own tags.
- **ShellCheck**: a new `shellcheck.yml` workflow lints every shell script on each push and pull request (warnings and errors fail), and `make lint` runs the same check locally.

### Documentation

- **Shorter README**: features, quick start, main settings, troubleshooting and credits; the details moved to `docs/` (usage, configuration, GPU, security, migration, development). Image sizes corrected (about 15 MB to download for the Alpine image), new sections on updating, reverse proxies and troubleshooting, `BTOP_IMAGE`, `BTOP_CONTAINER_NAME` and `BTOP_CERT_DIR` documented.
- **`BTOP_GID`**: the README said to set it in `.env`, where it had no effect; it goes in the compose `environment:` block.
- **AppArmor**: the README explains why the default Docker profile should stay on (`apparmor:unconfined` does not show more GPU processes with the non-root monitor).

## [1.7.1] - 2026-12-05

### Fixed

- **Esc menu did nothing**: since 1.6.2 every item of the Esc menu (`1` `2` `3`, arrows + Enter, `x`) answered "Syntax error" and the tool stayed the same. The launcher passed the item commands as `{ ... }` blocks, which tmux only parses in its configuration file; they are now plain commands, and `tests/test.sh` checks it.
- **Mouse in the Esc menu**: a click on an item now switches the tool (the menu was keyboard-only since 1.6.2). The menu is opened with mouse support, and the current tool is still selected when it opens.

### Security

- **Patched base packages**: both images now upgrade their base packages at build time. This ships busybox 1.37.0-r32 (CVE-2026-140044) in the Alpine image and libzstd1 1.5.7+dfsg-1+deb13u1 (CVE-2026-124851) in the `:nvidia` image, which the base images did not have yet.

## [1.7.0] - 2026-11-17

### Added

- **Install as an app (PWA)**: Chrome, Edge and Brave can install TopviewR in its own window with its own icon. The page builds the web manifest and the PNG icons itself (ttyd serves a single page). The icon is chosen with `BTOP_ICON` (`logo`, `btop`, `htop`, `nvtop`) or per shortcut with `?icon=` in the URL, which also sets the tab icon and the app name (`htop @ server`). HTTPS with a trusted certificate is needed for the install button.

## [1.6.3] - 2026-11-17

### Fixed

- **Footer menu click**: clicking `Esc: menu` in the bottom bar now opens the menu and keeps it open. The click was handled on mouse-down, so the release of the same click (outside the menu) closed it immediately; the action now runs on mouse-up.

### Changed

- **Release after the build**: the GitHub release is now created by the final `release` job of `build.yml` (`needs: build`), after both images are built, tested and pushed. `release.yml` is gone, so a tag can no longer publish a release before its images exist.

## [1.6.2] - 2026-11-17

### Fixed

- **Esc menu initial selection**: the menu now opens on the current tool (btop, htop or nvtop) instead of no selection, so the first arrow moves from the right place. It is opened by a fixed launcher script (`run-shell`, no user input) and is keyboard-only; the bottom bar and the tools keep the mouse. tmux 3.7c ignores `-C` when `-M` (mouse) is set, hence the launcher.

## [1.6.1] - 2026-11-17

### Fixed

- **Esc in nvtop**: the second Esc now closes the TopviewR menu instead of quitting nvtop and showing the tool chooser. nvtop treats Esc as quit on its main screen (`is_escape_for_quit`), so it is never forwarded; btop and htop still receive it for their own menus. nvtop's F2 Setup is unchanged.

## [1.6.0] - 2026-11-17

### Added

- **Version in the interface**: the TopviewR version is shown in the footer bar, the Esc menu and the tool chooser. The startup header keeps it and adds an `Update` line when a newer release exists.
- **Update check**: one HTTPS request to the GitHub releases API at container start, comparing the tag with the running version (`sort -V`). A newer release appears as `↑ vX.Y.Z` in the footer and in the menus, with the releases URL. `BTOP_UPDATE_CHECK=false` disables the request; offline, rate-limited or malformed responses are ignored.

### Fixed

- `BTOP_RESTORE_LAST` and `BTOP_UPDATE_CHECK` are now passed by the three compose files, so their `.env` values reach the container.
- `BTOP_ARGS` is no longer passed to htop or nvtop in the direct `BTOP_MENU=false` mode either.

## [1.5.1] - 2026-11-17

### Fixed

- **CI build**: the test suite now empties the config volume as root before removing it, so the job no longer fails after the last-tool test (the volume belongs to UID 10001).

## [1.5.0] - 2026-11-17

### Added

- **The last tool is remembered**: reconnecting, reloading the page, opening a new tab or restarting the container now starts the tool last used (btop, htop or nvtop) instead of going back to `BTOP_TOOL`. The choice is stored in `.last-tool` in the config volume and shared by the container's tabs (the most recent switch wins). `BTOP_TOOL` is the initial tool and the fallback; `BTOP_RESTORE_LAST=false` restores the old behavior, and deleting `config/.last-tool` forgets the choice. A nvtop that cannot start (no GPU) is not remembered.

### Fixed

- `BTOP_ARGS` is passed to btop only, even when `BTOP_TOOL` or the last tool is htop or nvtop.

## [1.4.1] - 2026-11-17

### Added

- **One compose file per case**: `docker-compose.yaml` (no GPU), `docker-compose.amd-intel.yaml` (`/dev/dri`) and `docker-compose.nvidia.yaml` (`:nvidia` image, `runtime: nvidia`), with a README section for each.
- **Host GPU group IDs documented** (AMD/Intel): the render group can be 109, 992 or anything else, the entrypoint applies its numeric GID directly, and `group_add` by name fails on Alpine. No compose change needed.

## [1.4.0] - 2026-11-10

Ships **btop 1.4.8**, **htop 3.5.3**, **nvtop 3.3.2** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`; and the new **`:nvidia`** image on **Debian 13** (htop 3.4.1), for `linux/amd64`.

### Added

- **NVIDIA GPUs**: new `:nvidia` image (`Dockerfile.nvidia`), on Debian because NVIDIA's `libnvidia-ml` is built for glibc and crashes btop and nvtop on Alpine. Same scripts, tests and hardening; use it with `runtime: nvidia`. It also works with AMD, Intel or no GPU. Tested on an RTX 3060 Ti (nvtop: usage, VRAM, temperature, power, processes; btop: GPU meter) and on an AMD Radeon 8060S.
- Startup header: NVIDIA GPUs in the GPU line, and the image base (Alpine or Debian).

### Changed

- **Esc menu**: **Esc a second time** now sends a real Esc to the tool, so btop's own menus (Options, Help, Quit) close as usual; `q` only closes the TopviewR menu, and **`x`** closes the session (was `q`, the tools' own quit key, easy to hit by mistake). `m` is gone.
- nvtop without a usable GPU is no longer started: the message says what to mount (`/dev/dri` for AMD/Intel, the `:nvidia` image for NVIDIA), and names the `:nvidia` image when the Alpine image sees an NVIDIA card.

## [1.3.0] - 2026-11-05

Ships **btop 1.4.8**, **htop 3.5.3**, **nvtop 3.3.2** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`.

### Security

- **The password no longer shows in the container logs**: at startup ttyd printed `credential: <base64 of user:pass>`, which anyone reading `docker logs` (Dozzle, Portainer...) could decode. `ttyd-cred.c` now masks that line, and it is no longer printed at the default log level anyway. `tests/test.sh` checks the base64 form too. Present since 1.0.0.

### Added

- **Startup header** in the logs: version, URL, auth mode (user name only), TLS, menu, UID/GID, log level, and a host summary (CPU, RAM, GPU render nodes, tool versions).
- **`BTOP_DEBUG`**: `true` brings back ttyd's notices (each connection, startup config).

### Changed

- **Quiet logs by default**: ttyd only logs errors and warnings (refused origins stay visible), instead of six libwebsockets lines per request.

## [1.2.1] - 2026-11-05

Ships **btop 1.4.8**, **htop 3.5.3**, **nvtop 3.3.2** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`.

### Security

- **The password no longer shows in `ps` on the host**: ttyd only takes it as `-c user:pass`, so with `pid: host` any account on the server (and the process lists of btop and htop) could read it. ttyd now gets `-c TTYD_CREDENTIAL` and a small `LD_PRELOAD` shim (`ttyd-cred.c`, built with the image) hands it the value from its environment, which only root can read. Without the shim ttyd refuses to start, it never runs without a password. `tests/test.sh` checks every command line. Present since 1.0.0.

## [1.2.0] - 2026-11-05

Ships **btop 1.4.8**, **htop 3.5.3**, **nvtop 3.3.2** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`.

### Added

- **Alt+1, Alt+2, Alt+3 switch tools at once** (btop, htop, nvtop), without opening the menu; the shortcuts are shown in the bottom bar and in the Esc menu. They work with or without Shift (AZERTY keyboards). Plain digits stay with the tools.
- **Project logos in the README**: btop, htop and nvtop logos next to their names in "Built on", copied unmodified from their repositories.

### Fixed

- **Closing the browser tab now ends the session**: with the hardened compose (`cap_drop: ALL`), ttyd (root) was not allowed to signal the non-root tool, so every closed tab left tmux and btop, htop or nvtop running for good. A small root `sh` now sits between ttyd and the tool; ttyd stops it and the session ends with it. Present since 1.0.0. `tests/test.sh` checks it with the hardened capabilities.

## [1.1.0] - 2026-11-05

Renamed from btop-web to **TopviewR**. Ships **btop 1.4.8**, **htop 3.5.3**, **nvtop 3.3.2** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`.

### Added

- **htop and nvtop**: `BTOP_TOOL=htop` or `BTOP_TOOL=nvtop` runs htop 3.5.3 or nvtop 3.3.2 instead of btop, with the same login, TLS and non-root protection. nvtop is compiled from source (checksum verified), it is not in Alpine stable. Their settings are saved in the config volume (`htop/`, `nvtop/`).
- **Switch tools from the browser**: a bottom bar with clickable `btop`, `htop`, `nvtop`, and `Esc` opens a switch menu on top of any tool (`m` still sends Esc to the tool, so btop's own menu stays reachable). Built on a locked-down tmux with every default binding removed: it cannot open a shell. `BTOP_MENU=false` keeps the old behavior.
- **Passwords removed from the tools environment**: htop's environment view could show `BTOP_PASS`.
- **Third-party licenses in the image**: license texts of btop, htop, nvtop and ttyd in `/usr/local/share/licenses/`, sources and licenses listed in the README; the image license label now reads `Apache-2.0 AND GPL-2.0-or-later AND GPL-3.0-or-later AND MIT AND ISC`.
- **GPU access for the non-root monitor**: when `/dev/dri/renderD*` is mounted, the monitor runs with its group (usually `render`) unless `BTOP_GID` is set.
- **TopviewR logo, favicon and page title**: the browser tab shows the TopviewR icon; the page is ttyd's own, taken from the installed ttyd at build time so it always matches its version. The default tab title is `TopviewR @ <hostname>`.
- **htop Black Night theme by default**: until another theme is picked in htop (F2, Colors), it is then saved in the config volume.

### Changed

- **Renamed to TopviewR**: the repository is now `Erreur32/TopviewR` (the old address redirects) and the image `ghcr.io/erreur32/topviewr`. The old image name `ghcr.io/erreur32/btop-web` still gets the same builds for now: only the `image:` line has to change, all `BTOP_*` variables stay the same.
- **Bigger text**: default font size is now 16 (`BTOP_FONT_SIZE`).

### Fixed

- **btop settings when another tool is the default**: `btop.conf` is created whatever `BTOP_TOOL` is, since the menu can start btop from htop or nvtop.

## [1.0.0] - 2026-11-04

First release. Ships **btop 1.4.8** and **ttyd 1.7.7** on **Alpine 3.24**, for `linux/amd64` and `linux/arm64`.

### Added

- **btop in the browser**: btop compiled from source (checksum verified, GPU support), served by ttyd.
- **Drop-in replacement for `bigbeartechworld/big-bear-btop`**: the old `GOTTY_AUTH_*` variables still work, so only the `image:` line of an existing compose file changes.
- **Hardened defaults**: btop runs as UID 10001 and cannot signal host processes, a password of at least 12 characters is required, WebSocket origin is checked, 3 sessions max.
- **Built-in HTTPS**: `BTOP_TLS=auto` generates a self-signed certificate kept in `/certs`.
- **Hardened compose** (`docker-compose.yaml`): no `privileged`, `cap_drop: ALL` plus 3 capabilities, read-only root filesystem, real host network and disks.
- **Local test server**: `scripts/dev.sh` builds the tree and runs it on port 7682 with the logs in the foreground.
- **Automation**: weekly rebuild with a Trivy scan, a PR when a new btop release is out, Dependabot, GitHub release on each tag.

### Fixed

- **arm64 build**: btop only compiles its Intel GPU sources on x86_64; they are now enabled on every architecture so the link no longer fails.
- **Zombie processes**: with `pid: host` tini is not PID 1; `TINI_SUBREAPER=1` lets it reap them (and removes the startup warning).
