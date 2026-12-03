#!/usr/bin/env zsh
# Usage: ops-notify.sh <topic> <body...>
# Sends <body> to the kith room mapped to <topic> in ~/.config/ops-notify/rooms.conf.
# Throttles to one send per 15s per cwd. Starts kithd if it is not running.
# Silent if kithd won't come up or the topic is unknown.

THROTTLE_SECS=15
CONF=~/.config/ops-notify/rooms.conf

topic=$1
shift
body=$*

[[ -z $topic || -z $body ]] && exit 0
[[ -r $CONF ]] || exit 0

room_id=$(grep "^${topic}=" "$CONF" | head -1 | cut -d= -f2-)
[[ -z $room_id ]] && exit 0

kith_sock() { print -l /run/user/$(id -u)/kith/*.sock(N) | grep -v '/signal-' | head -1 }

tries=1
if ! systemctl --user is-active -q kithd; then
  systemctl --user start kithd || exit 0
  # Its networks connect after the socket opens; retry the send for up to 20s.
  tries=20
fi
# A fresh kithd needs a moment to open its socket; wait up to 5s.
for _ in {1..20}; do
  sock=$(kith_sock)
  [[ -S $sock ]] && break
  sleep 0.25
done
[[ -S $sock ]] || exit 0

throttle_file=/tmp/ops-notify-last${PWD//\//_}
now=$(date +%s)
last=0
[[ -f $throttle_file ]] && last=$(< $throttle_file)
(( now - last < THROTTLE_SECS )) && exit 0
echo $now > $throttle_file

txn="ops-notify-${now}-$$"
payload=$(jq -n --arg r "$room_id" --arg b "$body" --arg t "$txn" \
  '{room_id:$r,draft:{body:$b,txn_id:$t,plain:true}}')

for (( i = 1; i <= tries; i++ )); do
  curl -fsS --max-time 5 \
    --unix-socket "$sock" \
    -H 'Content-Type: application/json' \
    --data "$payload" \
    "http://kithd/backend.v1.BackendService/Send" >/dev/null 2>&1 && break
  (( i < tries )) && sleep 1
done

exit 0
