source $SCRIPTS_PATH/notify-lib.sh

# Headphone battery formatting (formerly in the laptop's battery.sh).
# Battery icon, depending on battery level
get_battery_icon() {
  local icons=( 󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹 ) 
  local index=$(( $1 / 9 + 1))

  printf "${icons[index]} $1%%" 
}

get_battery_status() {
  # $2 should be the battery_state
  if [ "$2" != "discharging" ]; then
    printf "󰂄 $1%%"
  else
    echo "$(get_battery_icon $1)"
  fi
}

function bluetooth_status() {
    echo "$(bluetoothctl info $HEADPHONES_MAC_ADDR)"
}

function is_bluetooth_connected() {
    # Check if bluetooth service is active first
    if ! systemctl is-active --quiet bluetooth; then
        echo "no"
        return
    fi
    
    echo $(timeout 0.5s bluetoothctl info $HEADPHONES_MAC_ADDR | grep Connected | awk '{print $2}')
}

function show-headphones-message() {
    blStatus="$(bluetooth_status)"
    echo "$blStatus"
    name=$(echo "$blStatus" | grep -oP '(?<=Name: ).*')
    battery_level=$(echo "$blStatus" | grep -oP '(?<=Battery Percentage: ).*' | awk '{print $2}' | tr -d \(\))
    message="$(get_battery_status $battery_level)$(get_audio_status)"
    notify_send "$name $1" "$message" -i $ICONS_PATH/headphones.png -r 101043 -a "system-notify"
}
