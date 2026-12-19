#!/bin/sh
# CPU and RAM usage for the tmux status bar, read from /proc (no plugins).
#   sysstat.sh cpu   CPU busy % since the previous call (tmux calls it every status-interval)
#   sysstat.sh ram   RAM in use %, counting cache that can be freed as free (like `free`)
case "$1" in
cpu)
	state="${XDG_RUNTIME_DIR:-/tmp}/tmux-cpu-stat"
	# /proc/stat "cpu" line: user nice system idle iowait irq softirq steal ...
	read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
	total=$((user + nice + system + idle + iowait + irq + softirq + steal))
	idle_all=$((idle + iowait))
	if [ -r "$state" ]; then read -r prev_total prev_idle < "$state"; else prev_total=0 prev_idle=0; fi
	echo "$total $idle_all" > "$state"
	dt=$((total - prev_total)); di=$((idle_all - prev_idle))
	[ "$dt" -gt 0 ] || dt=1
	printf '%d%%' $(( (100 * (dt - di) + dt / 2) / dt ))
	;;
ram)
	awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2}
	     END {printf "%d%%", (100 * (t - a) + t / 2) / t}' /proc/meminfo
	;;
esac
