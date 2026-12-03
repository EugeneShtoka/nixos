# nixos

NixOS + home-manager config for `elitedesk`, my i3 desktop.

```
flake.nix               inputs: nixpkgs 25.11, unstable (claude-code), wezterm, kith, home-manager
hosts/elitedesk/        machine config and hardware scan
modules/                system modules: packages, user services, OliveTin, dirs, FHS compat
pkgs/                   own packages (clip-sync, filemanager1-common)
home/                   home-manager for eugene
  files/                dotfiles, linked into ~ out of the store (edits apply live)
  scripts/              ~/.scripts
```

Rebuild: `nixos-rebuild switch --flake ~/dev/nixos --sudo` (alias `rebuild`; `upgrade`
also runs `nix flake update` first).

## Private values

Nothing personal is committed. Emails, account names, hosts and work infrastructure
live in `~/.config/private/` (mode 700, untracked). The tracked config reads them:

| File | Read by |
|---|---|
| `env.sh` | zsh (`.zshenv`) and `~/.xprofile`: `PERSONAL_EMAIL`, `HEADPHONES_MAC_ADDR`, `VPS_*`, `AWS_*`, `JIRA_BASE_URL`, Google Drive names |
| `aliases.sh` | zsh (`zshrc.zsh`): work aliases |
| `scripts/` | work scripts, called by those aliases and the i3 `$mod+k` binding |
| `git/config` | git: `[user]` name and email |
| `ssh/config` | ssh: hosts and identity files |
| `neomutt/account.muttrc` | neomutt: the Gmail account |
| `hirdman.env` | the `hirdman` user service: `HIRDMAN_ADDR`, `HIRDMAN_WORKDIR`, `HIRDMAN_URL`, `HIRDMAN_ISSUE_URL`, `HIRDMAN_PR_URL`, `HIRDMAN_JIRA_ROOM`, `HIRDMAN_ISSUE_KEY`, `HIRDMAN_BRIEF_EVERY` |

Also kept out on purpose, as app-written state or because they name accounts:
`~/.config/kith/config.toml`, `~/.config/iamb/config.toml`,
`~/.config/notmuch/default/config`, `~/.config/goimapnotify/goimapnotify.json`,
`~/.config/copyq/copyq.conf`, `~/.config/qBittorrent/`.

On a new machine, restore those from a backup before the first switch.
Secrets themselves (tokens, API keys) stay in the keyring (`secret-tool`) or Bitwarden.
