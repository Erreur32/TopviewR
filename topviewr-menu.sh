#!/bin/sh
# Opens the TopviewR menu on the client that pressed Esc, with the current tool already selected.
# Fixed launcher: no user input. -M keeps the mouse on (the menu ignores it without -M when opened from the keyboard),
# but -M also makes tmux ignore -C (3.7c): the current tool is selected instead by sending the menu Down presses,
# counted from no selection: the first one stops on the first title row, then btop, htop, nvtop: 2, 3, 4.
# Item commands are plain strings: { } blocks only parse in tmux.conf, here they gave "Syntax error" (v1.6.2 to v1.7.0).
set -eu

client="${1:-}"
pane="${2:-}"
[ -n "$client" ] && [ -n "$pane" ] || exit 0

tool="$(tmux show-options -gv @tool 2>/dev/null || true)"
case "$tool" in
	htop)  downs='Down Down Down' ;;
	nvtop) downs='Down Down Down Down' ;;
	*)     downs='Down Down' ;;
esac

# Title rows end in the menu background colour: tmux compares an item's length in bytes (not its width) with the
# terminal width and appends a '>' to these UTF-8 rows, which this hides.
tmux display-menu -c "$client" -t "$pane" -M -O \
	-T '#[align=centre]#[fg=#9ca3af] @ #h · v#{@version}#{?@update,#[fg=#fbbf24] · update v#{@update}#[fg=#9ca3af],}' \
	-x C -y C -- \
	'-#[nodim]#[fg=#f9fafb]  ████████╗ ██████╗ ██████╗ ██╗   ██╗██╗███████╗██╗    ██╗#[fg=#86efac]██████╗ #[fg=#111827]' '' '' \
	'-#[nodim]#[fg=#e5e7eb]  ╚══██╔══╝██╔═══██╗██╔══██╗██║   ██║██║██╔════╝██║    ██║#[fg=#4ade80]██╔══██╗#[fg=#111827]' '' '' \
	'-#[nodim]#[fg=#d1d5db]     ██║   ██║   ██║██████╔╝██║   ██║██║█████╗  ██║ █╗ ██║#[fg=#22c55e]██████╔╝#[fg=#111827]' '' '' \
	'-#[nodim]#[fg=#9ca3af]     ██║   ██║   ██║██╔═══╝ ╚██╗ ██╔╝██║██╔══╝  ██║███╗██║#[fg=#16a34a]██╔══██╗#[fg=#111827]' '' '' \
	'-#[nodim]#[fg=#6b7280]     ██║   ╚██████╔╝██║      ╚████╔╝ ██║███████╗╚███╔███╔╝#[fg=#15803d]██║  ██║#[fg=#111827]' '' '' \
	'-#[nodim]#[fg=#4b5563]     ╚═╝    ╚═════╝ ╚═╝       ╚═══╝  ╚═╝╚══════╝ ╚══╝╚══╝ #[fg=#166534]╚═╝  ╚═╝#[fg=#111827]' '' '' \
	'' \
	'#{?#{==:#{@tool},btop},  >  ,     }btop     Alt+1   CPU, memory, disks, network, GPU  ' 1 'respawn-pane -k "/usr/local/bin/menu.sh --run btop"' \
	'#{?#{==:#{@tool},htop},  >  ,     }htop     Alt+2   processes                         ' 2 'respawn-pane -k "/usr/local/bin/menu.sh --run htop"' \
	'#{?#{==:#{@tool},nvtop},  >  ,     }nvtop    Alt+3   GPU #{@gpu}                       ' 3 'respawn-pane -k "/usr/local/bin/menu.sh --run nvtop"' \
	'' \
	'     Back to #{@tool}                               q    ' q '' \
	'     #{?#{==:#{@tool},nvtop},Close this menu,Esc to #{@tool}  (closes its own menus)}        Esc  ' Escape 'if -F "#{!=:#{@tool},nvtop}" "send-keys Escape"' \
	'     Close this session                             x    ' x 'kill-server' &

# display-menu waits until the menu closes: select the tool once it is drawn (keys sent with -K go to the menu)
sleep 0.2
# shellcheck disable=SC2086 # one word per key
tmux send-keys -c "$client" -K $downs
