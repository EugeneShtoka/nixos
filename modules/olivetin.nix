{ pkgs, ... }:

# OliveTin: web buttons for the chores done over SSH (unlock keyring, rebuild, bump, rollback,
# upgrade, gc, prune, logs, restart, reboot).
# A user service like hirdman, so the actions run as eugene with his git, ssh, keyring socket and
# `systemctl --user`. It listens on :1337, which only the tailnet reaches,
# like hirdman's :8787 (the VPS nginx serves it as https://ctl.cloud-surf.com).
# The 3k package: 25.11's olivetin 2025.11 is marked insecure.
let
  repo = "/home/eugene/dev/nixos";
  # Exact commands whitelisted in sudoers below; anything else still asks for the password.
  rebuild = "sudo nixos-rebuild switch --flake ${repo}";
  reboot = "sudo systemctl reboot";
  rollback = "sudo nixos-rebuild switch --rollback";
  gc = "sudo nix-collect-garbage --delete-older-than 14d";
  # Rebuilds build the checkout, so merges on GitHub need pulling first; autostash keeps local edits.
  # An autostash that conflicts still exits 0 and leaves markers in the checkout, so stop on unmerged files.
  pull = "git -C ${repo} pull --rebase --autostash && test -z \"$(git -C ${repo} ls-files -u)\"";
  # After a good rebuild only, so a broken update is never committed; a no-op lock change commits nothing.
  push = "{ git -C ${repo} diff --quiet flake.lock || git -C ${repo} commit -m 'flake.lock: update all inputs' flake.lock; }"
    + " && git -C ${repo} push";
  # Tells hirdman a login or unlock went through, so its tasks halted on it resume (their "event" triggers);
  # a board that is down doesn't fail the button.
  event = name: "{ curl -s -o /dev/null -X POST http://localhost:8787/api/events/${name} || true; }";
  # switch-to-configuration leaves user units running the old build. OliveTin restarts itself from a
  # transient timer a few seconds later, so the running action can finish and report first.
  restart = "systemctl --user restart kithd kith-notify hirdman"
    + " && systemd-run --user --on-active=3 systemctl --user restart olivetin";
  # Keeps the newest N generations of every profile and deletes the rest with everything only they
  # used: store paths, boot entries, nix's download caches. Root runs it with OliveTin's input.
  prune = pkgs.writeShellApplication {
    name = "nixos-prune";
    text = ''
      keep=''${1:-}
      [[ $keep =~ ^[1-9][0-9]*$ ]] || { echo "keep must be a whole number of 1 or more, got '$keep'" >&2; exit 1; }
      sw=/run/current-system/sw/bin
      shopt -s nullglob
      for p in /nix/var/nix/profiles/{system,default} /nix/var/nix/profiles/per-user/*/* \
               /root/.local/state/nix/profiles/* /home/*/.local/state/nix/profiles/*; do
        [[ -L $p && ! $p =~ -[0-9]+-link$ ]] || continue
        "$sw/nix-env" --profile "$p" --delete-generations "+$keep"
      done
      "$sw/nix-collect-garbage"
      "$sw/nix-store" --optimise
      rm -rf /root/.cache/nix /home/*/.cache/nix
      /nix/var/nix/profiles/system/bin/switch-to-configuration boot
      df -h /
    '';
  };

  # Monochrome Material Design icons, served from custom-webui and tinted by the theme (.mdi).
  mdiSvg = pkgs.fetchzip {
    url = "https://registry.npmjs.org/@mdi/svg/-/svg-7.4.47.tgz";
    hash = "sha256-7wQn4z0r1ebE2ovuF3H1ho2glB5x0bsax5rA7Q8/Ez4=";
  };
  mdi = name: ''<span class="mdi" style="--icon: url(/custom-webui/mdi/${name}.svg)"></span>'';

  # JSON is YAML. Arguments reach the command as env vars ($PASSWORD, $MESSAGE), never interpolated;
  # OliveTin refuses free-text arguments with `shell`, hence `exec` of a fixed bash script for those.
  configYaml = pkgs.writeText "config.yaml" (builtins.toJSON {
    pageTitle = "Elitedesk";
    themeName = "cobalt";
    showFooter = false;
    # The corner glyph only says "opens a popup", which every button here does.
    showNavigateOnStartIcons = false;
    # custom-webui/custom.js: the Actions and Logs icons in the header.
    enableCustomJs = true;
    defaultPopupOnStart = "execution-dialog-stdout-only";
    actions = [
      {
        title = "Unlock keyring";
        icon = mdi "key-variant";
        exec = [ "bash" "-c" "printenv PASSWORD | ~/.scripts/keyring-unlock.py && ${event "keyring-unlocked"}" ];
        arguments = [{ name = "password"; type = "password"; }];
      }
      {
        title = "AWS login";
        icon = mdi "aws";
        shell = "~/.scripts/aws-sso-login.sh && ${event "aws-login"}";
        # The device code expires after 10 minutes.
        timeout = 600;
        # A click while a login waits (its code lost with a closed tab) replaces it; the script kills the old one.
        maxConcurrent = 2;
      }
      {
        title = "Rebuild";
        icon = mdi "hammer-wrench";
        shell = "${pull} && ${rebuild} && ${restart}";
        timeout = 1800;
      }
      {
        title = "Bump apps";
        icon = mdi "arrow-up-bold-circle-outline";
        shell = "${pull} && ~/.scripts/nixos-bump.sh && ${rebuild} && ${restart}";
        timeout = 1800;
      }
      {
        title = "Upgrade";
        icon = mdi "package-up";
        shell = "${pull} && nix flake update --flake ${repo} && ${rebuild} && ${push} && ${restart}";
        timeout = 1800;
      }
      {
        title = "Roll back";
        icon = mdi "history";
        shell = "${rollback} && ${restart}";
        arguments = [{ type = "confirmation"; title = "Switch to the previous generation?"; }];
        timeout = 600;
      }
      {
        title = "Commit";
        icon = mdi "source-commit";
        exec = [ "bash" "-c" ''cd ${repo} && git add -A && git status --short && git commit -m "$MESSAGE" && git pull --rebase && git push'' ];
        arguments = [{ name = "message"; type = "raw_string_multiline"; }];
        timeout = 60;
      }
      {
        title = "Restart kith";
        icon = mdi "chat-processing-outline";
        shell = "systemctl --user restart kithd kith-notify";
      }
      {
        title = "Restart hirdman";
        icon = mdi "view-dashboard-outline";
        shell = "systemctl --user restart hirdman";
      }
      {
        title = "Status";
        icon = mdi "heart-pulse";
        shell = "systemctl --user status kithd kith-notify hirdman olivetin --no-pager --lines=15";
      }
      {
        title = "Clean up";
        icon = mdi "broom";
        shell = gc;
        timeout = 1800;
      }
      {
        title = "Prune generations";
        icon = mdi "delete-sweep-outline";
        exec = [ "bash" "-c" ''sudo nixos-prune "$KEEP"'' ];
        arguments = [{ name = "keep"; title = "Generations to keep"; type = "int"; default = "3"; }];
        timeout = 3600;
      }
      {
        title = "Reboot";
        icon = mdi "restart";
        shell = reboot;
        arguments = [{ type = "confirmation"; title = "Reboot elitedesk?"; }];
      }
    ];
  });

  # OliveTin reads config.yaml, custom-webui/themes/<themeName>/theme.css and custom-webui/custom.js
  # from its config dir.
  config = pkgs.linkFarm "olivetin-config" {
    "config.yaml" = configYaml;
    "custom-webui/themes/cobalt/theme.css" = ./olivetin-cobalt.css;
    "custom-webui/custom.js" = ./olivetin-custom.js;
    "custom-webui/favicon.svg" = ./olivetin-favicon.svg;
    "custom-webui/mdi" = "${mdiSvg}/svg";
  };
in
{
  environment.systemPackages = [ prune ];

  systemd.user.services.olivetin = {
    description = "OliveTin";
    # A user service is enabled for every user: without this the lightdm greeter starts its own copy,
    # which takes :1337 first and runs the buttons as lightdm.
    unitConfig.ConditionUser = "eugene";
    after = [ "network.target" ];
    wantedBy = [ "default.target" ];
    path = [ "/run/wrappers" "/run/current-system/sw" "/etc/profiles/per-user/eugene" ];
    serviceConfig = {
      ExecStart = "${pkgs.olivetin-3k}/bin/OliveTin -configdir ${config}";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  security.sudo.extraRules = [{
    users = [ "eugene" ];
    commands = map (command: { command = "/run/current-system/sw/bin/${command}"; options = [ "NOPASSWD" ]; })
      [ "nixos-rebuild switch --flake ${repo}" "systemctl reboot" "nixos-rebuild switch --rollback"
        "nix-collect-garbage --delete-older-than 14d" "nixos-prune" ];
  }];
}
