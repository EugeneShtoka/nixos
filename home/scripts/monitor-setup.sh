#!/usr/bin/env zsh
# Single-monitor desktop: run the first connected output at 4K/120 as primary.
# Called from ~/.xprofile before i3 starts.

output=$(xrandr | awk '/ connected/ {print $1; exit}')
[[ -z "$output" ]] && exit 0

echo "`date` monitor-setup: $output 3840x2160@120" >> $LOG_PATH
xrandr --output "$output" --mode 3840x2160 --rate 120 --primary
