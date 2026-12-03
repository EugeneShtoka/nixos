#!/usr/bin/env bash
# One-time move of elitedesk from the arch-install home checkout to this repo.
# Nothing is deleted: everything replaced is moved into $BAK. Run as eugene;
# it asks for sudo for the rebuild and for /etc.
set -euo pipefail

BAK="$HOME/.local/state/arch-install-cutover-$(date +%Y%m%d-%H%M)"
mkdir -p "$BAK/home" "$BAK/etc"
stash() { # stash <path relative to ~>: move it into the backup, if present
  if [[ -e "$HOME/$1" || -L "$HOME/$1" ]]; then
    mkdir -p "$BAK/home/$(dirname "$1")"
    mv "$HOME/$1" "$BAK/home/$1"
    echo "  moved ~/$1"
  fi
}

echo "1. Detach ~ from the arch-install checkout"
stash .git
stash .gitignore

echo "2. Old dotfiles that home-manager replaces or that would shadow it"
for p in .env .zshenv .zshrc .xprofile .gitconfig .scripts .icons .sounds .zshfn \
         .ssh/config \
         .config/i3 .config/dunst .config/wezterm .config/nvim .config/rimworld \
         .config/xdg-desktop-portal-termfilechooser .config/kith/commands \
         .config/neomutt/muttrc .config/neomutt/cobalt2.muttrc .config/neomutt/mailcap \
         .config/neomutt/setup.md \
         .config/copyq/copyq-commands.ini .config/copyq/themes/custom.ini \
         .config/vivaldi/styles .config/vivaldi/uBlock-filters \
         .config/yazi/yazi.toml .config/yazi/keymap.toml .config/yazi/init.lua \
         .config/yazi/package.toml .config/yazi/plugins \
         .config/rofi/launchers/type-4 \
         .config/gtk-3.0/settings.ini .config/fontconfig/fonts.conf \
         .config/xdg-desktop-portal/portals.conf \
         .config/dbus-1/services/org.freedesktop.Notifications.service; do
  stash "$p"
done

echo "3. Hand-installed binaries and user units now provided by Nix, and laptop leftovers"
for p in .local/bin/kith .local/bin/kithd .local/bin/kith-mcp .local/bin/clip-sync \
         .config/systemd/user/kithd.service .config/systemd/user/kithd@.service \
         .config/systemd/user/clip-sync.service \
         .config/systemd/user/default.target.wants/kithd.service \
         .config/systemd/user/default.target.wants/clip-sync.service \
         .config/systemd/user/filemanager1-common.service.d \
         .config/systemd/user/battery-alert.service .config/systemd/user/battery-alert.timer \
         .config/systemd/user/start-up-routine.service; do
  stash "$p"
done

echo "4. goimapnotify: mutt_oauth2.py now comes from the neomutt package"
G="$HOME/.config/goimapnotify/goimapnotify.json"
cp "$G" "$BAK/home/goimapnotify.json"
sed -i 's|python3 ~/.scripts/mutt_oauth2.py|python3 $MUTT_OAUTH2|' "$G"

echo "5. Rebuild from ~/dev/nixos"
nixos-rebuild switch --flake "$HOME/dev/nixos#elitedesk" --sudo

echo "6. Retire the old flake checkout and the unused install template"
sudo mv /etc/nixos-workstation "$BAK/etc/nixos-workstation"
sudo mv /etc/nixos "$BAK/etc/nixos"
sudo chown -R "$USER:users" "$BAK/etc"

echo "7. Restart user services onto the Nix units"
systemctl --user daemon-reload
systemctl --user restart kithd clip-sync filemanager1-common
systemctl --user start goimapnotify

echo
echo "Done. Backup: $BAK"
