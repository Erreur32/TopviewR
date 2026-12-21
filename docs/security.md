# Security model

[Back to the README](../README.md) | To report a vulnerability: [SECURITY.md](../SECURITY.md)

## What is protected

| Risk | Protection | Checked by |
|---|---|---|
| Killing host processes with the `k` key | the monitor runs as UID 10001 (`su-exec`), never root | `tests/test.sh`: `kill` on host PID 1 is refused |
| Password sniffed on the network | built-in TLS (`BTOP_TLS=auto`) | HTTPS test |
| Starting unprotected | refused without a password; 12 characters minimum | test |
| Malicious page opening the WebSocket | `ttyd -O` (origin checked) | test |
| A shell reached from the page | tmux switch layer with every default binding removed | test (binding list and Esc launcher) |
| Too many sessions | 3 clients max (`BTOP_MAX_CLIENTS`) | |
| Overpowered container | compose without `privileged`, `cap_drop: ALL` + 3 capabilities (`CHOWN`, `SETUID`, `SETGID`), `read_only`, `no-new-privileges` | |
| Known vulnerabilities in the image | Trivy scan on every build, base packages upgraded at build time, weekly rebuild | `make scan` |
| Password read in `ps` by another host account | ttyd gets `-c TTYD_CREDENTIAL`; a small `LD_PRELOAD` shim (`ttyd-cred.c`) swaps in the value from ttyd's environment, readable only by root | test |

## Known limits

- **Root on the host can still read the password** (`docker inspect`, the environment of ttyd), like any container secret, and so can members of the `docker` group. Use a dedicated password, never reused elsewhere.
- **No brute-force protection.** ttyd does not rate-limit attempts. Never expose the port to the Internet (see [Remote access](#remote-access)).
- **Update check**: one HTTPS request to `api.github.com` at container start, to read the latest release tag. No account and no personal data; the request reveals your IP to GitHub like any HTTPS request. `BTOP_UPDATE_CHECK=false` disables it.
- **ttyd itself runs as root** (it reads the certificates and starts the monitor); only the monitor, the keyboard-driven part, is non-root. A small root `sh` stays between ttyd and the tool: without `CAP_KILL`, ttyd may not signal the non-root tool, but it can stop this `sh`, which ends the whole session when the tab closes.
- **AppArmor**: keep Docker's default profile; `apparmor:unconfined` brings nothing to the non-root monitor (see [GPU](gpu.md#limits)).

## Remote access

TopviewR is meant for a LAN. From outside, use one of:

- **A VPN** (WireGuard, Tailscale...): nothing to change in TopviewR.
- **A reverse proxy with SSO** (Authelia, Authentik, oauth2-proxy...): set `BTOP_AUTH_HEADER` to the header the proxy fills with the user name (for example `Remote-User`). ttyd then trusts that header instead of asking for a password, so the port **must only be reachable by the proxy**: set `BTOP_BIND=127.0.0.1` (or a firewall rule) when the proxy runs on the same host. The proxy must forward WebSocket upgrades (`Upgrade` and `Connection` headers), and the `Host`/`Origin` it sends must match, or `ttyd -O` rejects the connection.
