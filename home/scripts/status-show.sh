#!/usr/bin/env zsh

source $SCRIPTS_PATH/volume.sh
source $SCRIPTS_PATH/notify-lib.sh

print_glyph() {
  printf "\u$1\n"
}

# CPU, RAM
cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{printf "%.0f%%", 100 - $1"%"}')
ram_usage=$(free -m | awk 'NR==2{printf "%.0f%%", $3*100/$2 }')

hardware_info="$(print_glyph 'f013') $cpu_usage $(print_glyph 'f2db') $ram_usage"

# Construct the message for notify-send
message="<span font='20px'>$(date +%d.%m.%Y)
$(date +%A)
$(get_audio_status)
$hardware_info</span>"

# Send the notification
notify_send "$(date +%H:%M)" "$message" --icon=" " -r 101039 -a "system-notify"

