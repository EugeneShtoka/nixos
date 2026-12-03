#!/usr/bin/env bash
# Bump kith and hirdman to their latest main, commit and push; `rebuild` then switches.
# Builds the system first so a broken bump is never committed; hirdman's vendorHash lives
# here, so a change in its Go deps is fixed from the hash the build reports.
set -euo pipefail
cd ~/dev/nixos

nix flake update --flake . kith hirdman
git diff --quiet flake.lock && { echo "kith and hirdman already at latest"; exit 0; }

build() { nix build --no-link .#nixosConfigurations.elitedesk.config.system.build.toplevel 2>&1; }
if ! out=$(build); then
  got=$(grep -A3 "hirdman.*go-modules.drv" <<<"$out" | grep -oP 'got:\s+\Ksha256-\S+') \
    || { echo "$out"; exit 1; }
  sed -i "s|vendorHash = \"sha256-[^\"]*\"|vendorHash = \"$got\"|" pkgs/hirdman.nix
  out=$(build) || { echo "$out"; exit 1; }
fi

rev() { jq -r ".nodes[\"$1\"].locked.rev[:7]" flake.lock; }
git commit -m "kith, hirdman: bump to $(rev kith), $(rev hirdman)" flake.lock pkgs/hirdman.nix
git push
