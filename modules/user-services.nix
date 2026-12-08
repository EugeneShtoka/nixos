{ pkgs, kith, hirdman-src, ... }:

# Eugene's own tools and daemons. Before this module they were built by hand into
# ~/.local/bin with unit files copied into ~/.config/systemd/user.
let
  clip-sync = pkgs.callPackage ../pkgs/clip-sync.nix { };
  hirdman = pkgs.callPackage ../pkgs/hirdman.nix { src = hirdman-src; };
in
{
  imports = [ kith.nixosModules.default ];

  # kith chat client + kithd sync daemon + kith-mcp (Claude Code's Matrix/Slack/WhatsApp server).
  programs.kith = {
    enable = true;
    daemon.enable = true;
  };
  # Like hirdman's below: only for eugene, or the lightdm greeter's user manager crash-loops them without a config.
  systemd.user.services.kithd.unitConfig.ConditionUser = "eugene";
  systemd.user.services.kith-notify.unitConfig.ConditionUser = "eugene";

  # Clipboard sync with the laptop; reads ~/.config/clip-sync/config.toml.
  environment.systemPackages = [ clip-sync ];
  systemd.user.services.clip-sync = {
    description = "Clipboard sync daemon";
    unitConfig.ConditionUser = "eugene";
    after = [ "network.target" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${clip-sync}/bin/clip-sync";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # Hirdman on :8787, reachable over the tailnet only (tailscale0 is trusted, nothing else is
  # opened). Its buttons open Claude sessions in HIRDMAN_WORKDIR via the wezterm mux server, and Jira
  # updates/triage and the scheduled brief run `claude -p`, so it runs as the user with the
  # shell's private env; HIRDMAN_* values live in ~/.config/private/hirdman.env.
  systemd.user.services.hirdman = {
    description = "Hirdman";
    # A user service is enabled for every user: without this the lightdm greeter starts its own empty
    # board, which can take :8787 first.
    unitConfig.ConditionUser = "eugene";
    after = [ "network.target" ];
    wantedBy = [ "default.target" ];
    path = [ "/run/current-system/sw" "/etc/profiles/per-user/eugene" ];
    script = ''
      [[ -f ~/.config/private/env.sh ]] && source ~/.config/private/env.sh
      [[ -f ~/.config/private/hirdman.env ]] && source ~/.config/private/hirdman.env
      exec ${hirdman}/bin/hirdman
    '';
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # ZMK Studio over USB HID. Shipped as its own 50- rules file: `extraRules` lands in
  # 99-local, after 73-seat-late, where TAG+="uaccess" no longer takes effect.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/50-zmk.rules" ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="615e", MODE="0666", TAG+="uaccess"
    '')
  ];
}
