# Development and automation

[Back to the README](../README.md)

## Build and test

```sh
make lint          # ShellCheck on all shell scripts (same check as CI)
make build         # local image topviewr:dev (host architecture)
make test          # build + end-to-end tests (needs Docker and python3)
make build-nvidia  # Debian (NVIDIA) variant, topviewr:dev-nvidia
make test-nvidia   # same tests on the NVIDIA variant
make scan          # Trivy: fixable CRITICAL and HIGH vulnerabilities
make buildx        # amd64 + arm64 without push (needs QEMU/binfmt for arm64)
scripts/dev.sh     # local test server from this tree (hardened compose, port 7682, logs in the foreground)
REGISTRY=ghcr.io/erreur32 make push
```

`scripts/dev.sh` combines `docker-compose.yaml` with [`docker-compose.local.yml`](../docker-compose.local.yml), which builds the image from the working tree.

Tests live in [`tests/test.sh`](../tests/test.sh) (shell) and [`tests/ws_client.py`](../tests/ws_client.py) (minimal ttyd WebSocket client that logs in and opens a terminal).

## Bumping a bundled tool by hand

btop: change `BTOP_VERSION` and `BTOP_SHA256` in `Dockerfile` **and** `Dockerfile.nvidia`:

```sh
curl -fsSL https://github.com/aristocratos/btop/archive/refs/tags/vX.Y.Z.tar.gz | sha256sum
```

nvtop works the same way (`NVTOP_VERSION`, `NVTOP_SHA256`), as does ttyd in `Dockerfile.nvidia` (`TTYD_VERSION`, `TTYD_SHA256`). htop, ttyd and tmux in the Alpine image come from Alpine packages.

## Image tags

| Tag | What it is | When to use it |
|---|---|---|
| `latest` | newest release, rebuilt every Monday | automatic updates (Watchtower, Dockhand...) |
| `vX.Y.Z` | a TopviewR release (see [CHANGELOG](../CHANGELOG.md)), never rewritten | pin a known version |
| `1.4.8` | last build shipping btop 1.4.8 | follow one btop version, still get Alpine fixes |
| `1.4.8-YYYYMMDD` | a dated build (weekly or release) | rollback |
| `nvidia`, `vX.Y.Z-nvidia`, `1.4.8-nvidia`, `1.4.8-YYYYMMDD-nvidia` | the same, Debian variant for NVIDIA GPUs (amd64) | NVIDIA hosts, see [GPU](gpu.md) |

TopviewR has its own version; the btop version it ships is in the `io.btop.version` image label and in the changelog.

## Automation (GitHub)

- `build.yml`: on every push, every PR and every Monday. Build, tests and Trivy every time. The images are published only on a `vX.Y.Z` tag, on the Monday rebuild and when the workflow is run by hand on `main` (both rebuild the newest release, not `main`), not on each merge: multi-arch push to `ghcr.io/erreur32/topviewr` (and to the old name `ghcr.io/erreur32/btop-web` during the transition) with tags `latest`, `1.4.8` and `1.4.8-YYYYMMDD`. The images are first pushed without a tag; once both variants are built, tested and pushed, the `publish` job tags them. For a release it sets `vX.Y.Z`, creates the GitHub release with the matching CHANGELOG section, and moves `latest` and the other tags last. Only the newest release moves them: not a pre-release (`vX.Y.Z-rc.1`), nor an older tag that is run again. A `vX.Y.Z` image that already exists is kept. A manual run on a tag only builds and tests. The tagging is in `.github/scripts/publish-images.sh`.
- `btop-release.yml`: every Monday, opens a PR when a new btop release is out. PRs created with `GITHUB_TOKEN` do not trigger CI: close and reopen it, or run `build` by hand.
- `shellcheck.yml`: ShellCheck on every shell script, on every push and every PR; warnings and errors fail, style notes do not.
- `codeql.yml`: CodeQL analysis of the workflows and the Python test client, on every push, every PR and every Monday.
- Dependabot: GitHub Actions (grouped in one PR) and base image versions, plus security alerts and fixes.
- Snyk: GitHub integration (no workflow job), checks pull requests and monitors the repository.
