# Using TopviewR in the browser

[Back to the README](../README.md)

## The bottom bar

The page opens on the last tool used (on the first start, `BTOP_TOOL`, btop unless set) with a one-line bar at the bottom:

```
 TopviewR v1.7.1 @ host   Alt+1 [ btop ]  Alt+2 htop   Alt+3 nvtop     ↑ v1.8.0  Esc: menu
```

- **Click** `btop`, `htop` or `nvtop` in the bar, or press **Alt+1**, **Alt+2**, **Alt+3** (with or without Shift, so AZERTY keyboards work too), to switch at once. Plain `1`, `2`, `3` stay with the tools (btop shows or hides its boxes, htop searches a PID).
- **Quitting a tool** (`q`, `F10`) shows a small list to pick another one.
- Inside a tool, the mouse keeps working as usual (btop and htop are clickable).

## The Esc menu

- **Esc** opens the switch menu on top of any tool: `1` btop, `2` htop, `3` nvtop (or arrows + Enter, or a click on an item). The cursor starts on the current tool.
- You can also click **Esc: menu** in the footer: the click is handled on release, so the menu stays open.
- **Esc a second time** closes the menu; for btop and htop it also sends a real Esc to the tool (btop's own Options/Help/Quit menus, a search in htop). nvtop never gets it: on its main screen Esc quits, so the second Esc only closes the TopviewR menu.
- `q` closes the menu and goes back to the tool, `x` closes the session.

## Last tool used

The last tool started is written to `./config/.last-tool` and used again on the next connection (reconnection, page reload, new tab, container restart). `BTOP_TOOL` is the initial tool and the fallback.

- `BTOP_RESTORE_LAST=false` always starts on `BTOP_TOOL`; deleting `./config/.last-tool` forgets the choice.
- The file is shared by the container, so with several tabs open the most recent switch wins.
- `BTOP_MENU=false` starts the tool directly, without the bar and the menu (behavior before v1.1.0).

## Version and update notice

The footer, the Esc menu and the tool chooser show the TopviewR version. At container start, TopviewR makes one HTTPS request to the GitHub releases API; when a newer release exists, the footer shows `↑ vX.Y.Z` and the menus say where to get it. `BTOP_UPDATE_CHECK=false` disables that request; offline or rate-limited requests are ignored.

## How the switch layer stays safe

This layer is a locked-down tmux: every default tmux binding is removed (no prefix key, no command prompt, no new window or split), so it cannot open a shell; the only actions are starting one of the three tools and closing the session. The Esc menu is opened by a fixed launcher (`topviewr-menu.sh`, no user input); `tests/test.sh` checks the binding list and the launcher. Each browser tab gets its own tmux instance, destroyed when the tab closes.

## Install as an app (PWA)

TopviewR can be installed as an app from Chrome, Edge or Brave (address bar install icon, or menu, *Install TopviewR*): its own window without tabs or address bar, and its own icon on the desktop, taskbar or phone home screen. Chrome only offers it over **HTTPS with a trusted certificate** (behind a reverse proxy, or after trusting the self-signed one); on `http://` or an untrusted certificate there is no install button.

**Choosing the icon**: `logo` (TopviewR, default), `btop`, `htop` or `nvtop`.

- For the whole server: `BTOP_ICON=htop` in `.env`.
- Per shortcut: add `?icon=` to the URL before installing, for example `https://server:7681/?icon=nvtop`. You can install several apps from the same server, one per tool, each with its own icon and name (`nvtop @ server`). The installed app keeps its icon.

The page builds its manifest and PNG icons itself, because ttyd serves a single page and nothing else. There is no service worker: the app needs the server to be reachable, like the page itself.
