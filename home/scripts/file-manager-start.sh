#!/usr/bin/env zsh

if [[ $1 == --window ]]; then
    setsid wezterm start -- yazi &>/dev/null
else
    $SCRIPTS_PATH/wezterm-focus-or-launch.sh "File browser" yazi
fi
