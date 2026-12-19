#!/bin/sh
# Battery for the tmux status bar. `battery.sh icon` prints an icon for the charge
# level (or charging); `battery.sh` prints the percentage. Prints nothing without a battery.
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
[ -n "$bat" ] || exit 0
cap=$(cat "$bat/capacity")
status=$(cat "$bat/status")

if [ "$status" = "Charging" ]; then icon="󰂄"
elif [ "$cap" -ge 90 ]; then icon="󰁹"
elif [ "$cap" -ge 70 ]; then icon="󰂀"
elif [ "$cap" -ge 50 ]; then icon="󰁾"
elif [ "$cap" -ge 30 ]; then icon="󰁼"
elif [ "$cap" -ge 15 ]; then icon="󰁻"
else icon="󰂃"
fi
if [ "$1" = icon ]; then printf '%s ' "$icon"; else printf '%s%%' "$cap"; fi
