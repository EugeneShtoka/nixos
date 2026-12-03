#!/usr/bin/env zsh

alias zrc='source $SCRIPTS_PATH/zsh-reload-config.sh'
alias bw-unlock='source $SCRIPTS_PATH/bw-unlock.sh'
alias bw-create='source $SCRIPTS_PATH/bw-create.sh'
alias bw-item='source $SCRIPTS_PATH/bw-item.sh'
alias keyring-unlock='$SCRIPTS_PATH/keyring-unlock.py'
alias bw-pass='source $SCRIPTS_PATH/bw-copy-pass.sh'
alias postal-code='source $SCRIPTS_PATH/postal-code-get.sh'

alias gsd='git stash && git switch $GIT_DEFAULT_BRANCH && git pull && clear'
alias grf='git checkout $GIT_DEFAULT_BRANCH --'
alias gsp='git switch -'
alias gsb='git fetch && git switch'
alias gpl='git pull'
alias ghr='git reset --hard HEAD^ && git pull'

alias gsq=$SCRIPTS_PATH/git-squash.sh
alias gpc=$SCRIPTS_PATH/git-push-commit.sh
alias gcpr=$SCRIPTS_PATH/git-create-pull-request.sh
alias gor=$SCRIPTS_PATH/git-open-repo.sh
alias git-alias-default-branch='git symbolic-ref refs/heads/$GIT_DEFAULT_BRANCH refs/heads/$(git rev-parse --abbrev-ref HEAD)'

alias ls='eza --icons -a'
alias la='eza --icons -al'
alias clr='clear'
alias psgrep='ps aux | grep -v grep | grep -i -e VSZ -e'
alias mnt='sudo mount'
alias clbr='xclip -selection clipboard'
alias opc=$SCRIPTS_PATH/output-parse-and-copy.sh
alias gmn=$SCRIPTS_PATH/gemini-call.sh
alias calc=$SCRIPTS_PATH/calculate.sh
alias timer=$SCRIPTS_PATH/timer-set.sh
alias alarm=$SCRIPTS_PATH/alarm-set.sh
alias rebuild='nixos-rebuild switch --flake ~/dev/nixos --sudo'
alias upgrade='nix flake update --flake ~/dev/nixos && rebuild'
alias bump=$SCRIPTS_PATH/nixos-bump.sh

alias epub-download='c search -e epub -r 50'
alias book-download='libgen search -r 50'
alias mail=$SCRIPTS_PATH/email-start.sh
alias file-manager=$SCRIPTS_PATH/file-manager-start.sh

alias tsm='ticker --config ~/.config/ticker/market.yaml --show-separator'
alias tsp='ticker --config ~/.config/ticker/portfolio.yaml --show-summary --show-positions --show-separator'

alias microphone-mute='pactl set-source-mute $(pactl get-default-source) 1'
alias microphone-unmute='pactl set-source-mute $(pactl get-default-source) 0'

alias neomutt='wezterm cli set-tab-title "Email" 2>/dev/null; command neomutt'
