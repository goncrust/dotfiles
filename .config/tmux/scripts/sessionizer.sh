#!/usr/bin/env bash
# M-s session picker, run by tmux inside a popup. Lists the open sessions (󰆍)
# and the folders in ~/dev (󰉋), and switches to the one you pick:
#   - an open session: switch to it
#   - a ~/dev folder: switch to its session, creating it there if needed
#   - anything else you type + Enter: a new session with that name, in ~
# Ctrl-x on an open session kills it.
#
# Usage (from tmux.conf): sessionizer.sh <client_name>
client="$1"
dev="$HOME/dev"

# tmux session names can't contain "." or ":"
name_for() { local n="${1//./_}"; printf '%s' "${n//:/_}"; }

list() {
	local current sessions d
	current=$(tmux display -p -c "$client" '#S')
	sessions=$(tmux list-sessions -F '#{session_name}' | grep -vxF "$current")
	[ -n "$sessions" ] && printf '󰆍 %s\n' $sessions
	# ~/dev folders that don't already have a session
	find "$dev" -mindepth 1 -maxdepth 1 -type d -not -name '.*' -printf '%f\n' 2>/dev/null |
		sort -f | while read -r d; do
			grep -qxF "$(name_for "$d")" <<<"$sessions" || printf '󰉋 %s\n' "$d"
		done
}

# The ctrl-x reload calls this script back with --list to rebuild the list
if [ "$2" = --list ]; then list; exit; fi

out=$(list | fzf --reverse --no-sort --print-query \
	--prompt '  session › ' \
	--header 'Enter: switch / create  ·  C-x: kill session  ·  Esc: cancel' \
	--bind "ctrl-x:execute-silent(l={}; [ \"\${l%% *}\" = 󰆍 ] && tmux kill-session -t \"=\${l#* }\")+reload($0 $client --list)")
rc=$?
# fzf: 0 = picked a line, 1 = no line matched (use the typed text), 130 = Esc
[ "$rc" -le 1 ] || exit 0

query=$(sed -n 1p <<<"$out")
pick=""
[ "$rc" -eq 0 ] && pick=$(sed -n 2p <<<"$out")

if [ -n "$pick" ]; then
	kind=${pick%% *}; item=${pick#* }
	if [ "$kind" = 󰆍 ]; then
		tmux switch-client -c "$client" -t "=$item"
		exit
	fi
	name=$(name_for "$item"); dir="$dev/$item"
else
	[ -n "$query" ] || exit 0
	name=$(name_for "$query"); dir="$HOME"
fi

tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$dir"
tmux switch-client -c "$client" -t "=$name"
