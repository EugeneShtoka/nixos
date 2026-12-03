#!/usr/bin/env zsh
xclip -o -selection clipboard \
  | $HOME/go/bin/clipkit --collapse --strip-borders --strip-timestamps \
  | xclip -i -selection clipboard \
&& sleep 0.05 \
&& xdotool key --clearmodifiers ctrl+v
