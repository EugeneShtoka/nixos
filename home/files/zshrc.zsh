# Interactive zsh, sourced from the home-manager .zshrc. Completion, history,
# plugins, fzf, zoxide and atuin are set up there; this file is the rest.

# Zsh functions
fpath=($ZSHFN_PATH $fpath)
autoload -Uz $fpath[1]/*(.:t)

git_prompt_info_wrapper() {
	if git rev-parse --git-dir &>/dev/null 2>&1; then
		echo $(git_super_status)
	else
		echo $Status
	fi
}

PROMPT='%B%~%b$(git_prompt_info_wrapper) '

# Aliases
alias gst='git status'
source $SCRIPTS_PATH/aliases.sh
source $SCRIPTS_PATH/aliases-terminal.sh
source $SCRIPTS_PATH/aliases-games.sh
source $SCRIPTS_PATH/aliases-projects.sh
[[ -f ~/.config/private/aliases.sh ]] && source ~/.config/private/aliases.sh

# Prefix-based history search on up/down arrows
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^Z" clear-screen
bindkey -r "^L"
