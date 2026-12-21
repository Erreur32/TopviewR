# GPU (btop and nvtop)

[Back to the README](../README.md)

Two images, same tools, scripts and hardening. Both start fine without a GPU: nvtop then says what to mount instead of crashing, and the startup header lists what it found.

| Image | Base | GPU | Download (on disk) |
|---|---|---|---|
| `ghcr.io/erreur32/topviewr:latest` | Alpine 3.24 (musl), amd64 + arm64 | AMD, Intel | ~15 MB (~50 MB) |
| `ghcr.io/erreur32/topviewr:nvidia` | Debian 13 (glibc), amd64 | **NVIDIA**, AMD, Intel | ~40 MB (~155 MB) |

NVIDIA needs its own image: btop and nvtop read NVIDIA GPUs through `libnvidia-ml`, which the NVIDIA container runtime mounts from the host driver. That library is built for glibc and crashes the tools on Alpine (musl).

Both GPU files are the default [`docker-compose.yaml`](../docker-compose.yaml) plus a few lines. Check with `docker logs <container>`: the `GPU` line of the startup header must list your GPU, not `none`.

## No GPU

[`docker-compose.yaml`](../docker-compose.yaml), as is. btop and htop work fully; nvtop says it found no GPU and what to mount.

## AMD or Intel

[`docker-compose.amd-intel.yaml`](../docker-compose.amd-intel.yaml) adds the GPU render nodes:

```yaml
    devices:
      - /dev/dri:/dev/dri
```

On most hosts `/dev/dri/renderD*` belongs to the `render` group (mode 0660); the entrypoint runs the monitor with that group, so it can open the GPU while staying non-root. Startup header: `GPU  1 render node(s) in /dev/dri`.

### Group IDs on the host

Nothing to configure, whatever the host distribution and its GID choices: the entrypoint reads the **numeric** GID of the mounted render node and runs the monitor with it (`su-exec UID:GID`), so a `render` group at 109 on Debian, 992 on some ROCm hosts, or anything else works as is. No `/etc/group` entry is needed inside the container, and `group_add` is not required.

```bash
getent group render                    # optional, to see the host GID
stat -c '%g %a %n' /dev/dri/renderD*   # what the entrypoint picks up
```

- The `Runs as` line of the startup header must show that GID (`docker logs <container>`).
- `group_add: [render]` or `group_add: [video]` (by **name**) fails on the Alpine image: there are no `render`/`video` entries in its `/etc/group`, so Docker stops with `Unable to find group render: no matching entries in group file`. If you ever need one, use the numeric GID (`group_add: ["992"]`).
- `video` (44) is not needed for `renderD*` (they are `root:render 0660`); it only matters for legacy `card0` nodes.
- To force another group, add `BTOP_GID: "992"` (your GID) to the compose `environment:` block: the compose files do not pass it from `.env`. It overrides the detected one, and the node must be readable by that group.

## NVIDIA

1. Install the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) on the host: `docker info | grep -i runtimes` must list `nvidia`.
2. Use [`docker-compose.nvidia.yaml`](../docker-compose.nvidia.yaml), which changes two lines:

```yaml
    image: ghcr.io/erreur32/topviewr:nvidia   # fixed: BTOP_IMAGE in .env does not apply here
    runtime: nvidia
```

The image already sets `NVIDIA_VISIBLE_DEVICES=all` and `NVIDIA_DRIVER_CAPABILITIES=utility` (usage, VRAM, temperatures, processes: all the tools need), so no `devices:` or `environment:` lines are needed. Same read-only, non-root, no-new-privileges setup. Startup header: `GPU  1 render node(s) in /dev/dri, 1 NVIDIA GPU(s)` and `Image  Debian 13.x, NVIDIA ready`.

The image is fixed in that file on purpose: with the default `.env` (`BTOP_IMAGE=...:latest`), a `${BTOP_IMAGE}` line would silently run the Alpine image, where NVIDIA cannot work.

## Tested hardware

Tested on 2026-11-10 with the hardened compose (non-root, read-only):

| GPU | btop | nvtop |
|---|---|---|
| AMD (amdgpu), Radeon 8060S | ✅ via `/sys` (integrated GPUs too, new in btop 1.4.8) | ✅ via libdrm: usage, clocks, VRAM, temperature, power, processes |
| NVIDIA (`:nvidia` image), RTX 3060 Ti, driver 550 | ✅ GPU meter | ✅ via NVML: usage, clocks, VRAM, temperature, fan, power, processes (other users' too) |
| Intel (i915 / xe) | partial: usage needs `perf` access, blocked for non-root when `kernel.perf_event_paranoid` > 2 (Debian default: 3) | ✅ via libdrm (not tested on hardware) |

## Limits

- **Per-process GPU usage on AMD and Intel** is read from `/proc/<pid>/fdinfo`. As a non-root user, nvtop only sees it for processes it is allowed to inspect: global usage, VRAM and temperatures are shown, but GPU processes owned by root or by other users may be missing from the process list. That is the price of running non-root. NVIDIA reports processes through the driver, so they all show.
- **AppArmor: keep the default profile.** `apparmor:unconfined` does not bring those processes back: the monitor runs as UID 10001 without `SYS_PTRACE`, so the kernel refuses these reads whatever the AppArmor profile. It would only remove a protection from a web terminal exposed on the network. The default profile only becomes the limit if you set `BTOP_UID` to a real host account, which is not recommended.
- The `:nvidia` image ships Debian's **htop 3.4.1** (Alpine: 3.5.3); btop, nvtop and ttyd are the same versions, built from source.
