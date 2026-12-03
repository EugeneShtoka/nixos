{ config, ... }:

# Eugene's home. Tracked dotfiles live in ./files and scripts in ./scripts; both are
# linked into ~ out of the store, so edits in this checkout apply without a rebuild.
#
# Personal data (emails, phone-bearing IDs, hosts, work infrastructure) is never in
# this repo: it lives in ~/.config/private (see ../README.md), which the tracked
# config sources or includes.
{
  imports = [
    ./shell.nix
    ./desktop.nix
    ./mail.nix
  ];

  home.username = "eugene";
  home.homeDirectory = "/home/eugene";
  home.stateVersion = "25.11";

  # Shared helper for the other modules: an out-of-store link into this checkout.
  _module.args.repoLink = path:
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/nixos/home/${path}";
}
