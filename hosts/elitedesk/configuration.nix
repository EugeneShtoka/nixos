{ pkgs, wezterm, ... }:

{
  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # EliteDesk 800 G4 hangs on deep C-states / i915 power saving; this is what
  # kept the old homelab install stable (instead of booting with acpi=off).
  boot.kernelParams = [ "intel_idle.max_cstate=2" "i915.enable_rc6=0" "i915.enable_guc=0" ];
  # Suspected faulty core: 4 of the 6 kernel faults of 18-30 Dec 2026 were on CPU 4. Keep it offline.
  systemd.tmpfiles.rules = [ "w /sys/devices/system/cpu/cpu4/online - - - - 0" ];
  systemd.settings.Manager = {
    RuntimeWatchdogSec = "2min";
    RebootWatchdogSec = "30s";
  };
  # The box still hard-freezes and the watchdog resets it with nothing in the journal.
  # Panicking on a lockup makes the kernel write its last log to EFI pstore, which
  # systemd-pstore copies to /var/lib/systemd/pstore on the next boot.
  boot.kernel.sysctl = {
    "kernel.softlockup_panic" = 1;
    "kernel.hardlockup_panic" = 1;
    "kernel.softlockup_all_cpu_backtrace" = 1;
    "kernel.hardlockup_all_cpu_backtrace" = 1;
    "kernel.panic" = 10;
  };

  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = with pkgs; [ intel-media-driver ];

  # Host
  networking.hostName = "elitedesk";
  networking.networkmanager.enable = false;
  networking.useNetworkd = true;
  systemd.network.enable = true;
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "eno1";
    networkConfig.DHCP = "yes";
  };
  services.resolved.enable = true;

  time.timeZone = "Europe/Sofia";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings.LC_TIME = "en_GB.UTF-8";
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
  zramSwap.enable = true;
  services.journald.extraConfig = "SystemMaxUse=500M";

  # User
  users.users.eugene = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" "input" "uucp" ];
    shell = pkgs.zsh;
    # Keep the user manager (and the wezterm mux server) running without a login.
    linger = true;
    initialPassword = "changeme";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA1FdIL4ppMvyAIYftsGZ/NvIIHDDUwmf64iIGAy3Ujj"
    ];
  };
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA1FdIL4ppMvyAIYftsGZ/NvIIHDDUwmf64iIGAy3Ujj"
  ];
  security.sudo.wheelNeedsPassword = true;
  programs.zsh.enable = true;
  # home-manager writes dconf settings (GTK theme); needs the dconf D-Bus service
  programs.dconf.enable = true;

  # Remote access
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };
  services.tailscale.enable = true;
  # Tailnet peers (laptop, phone) reach syncthing etc. directly.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Desktop: i3 + lightdm
  services.xserver = {
    enable = true;
    xkb = { layout = "us"; model = "pc105"; options = "altgr-intl"; };
    windowManager.i3.enable = true;
    displayManager.lightdm.enable = true;
  };
  services.displayManager.defaultSession = "none+i3";

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };
  hardware.bluetooth.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.lightdm.enableGnomeKeyring = true;

  # Every hardware reset relocks the login keyring, and kithd waits until someone unlocks it.
  # This unlocks it at boot with the password sealed to this box's TPM, created once with:
  #   sudo install -d -m 0700 /etc/credstore.encrypted
  #   systemd-ask-password -n | sudo systemd-creds encrypt --with-key=tpm2 --name=keyring-pw - /etc/credstore.encrypted/keyring-pw
  systemd.services.keyring-unlock = {
    description = "Unlock eugene's login keyring";
    wantedBy = [ "multi-user.target" ];
    after = [ "user@1000.service" ];
    unitConfig = {
      ConditionPathExists = "/etc/credstore.encrypted/keyring-pw";
      # Retries up to ~20 min: after a burst of resets the TPM's dictionary-attack lockout can
      # refuse the unseal for ~10 min.
      StartLimitIntervalSec = 1200;
      StartLimitBurst = 20;
    };
    serviceConfig = {
      Type = "oneshot";
      User = "eugene";
      Environment = "XDG_RUNTIME_DIR=/run/user/1000";
      LoadCredentialEncrypted = "keyring-pw";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.python3.withPackages (ps: [ ps.jeepney ])}/bin/python3 ${../../home/scripts/keyring-unlock.py} < \"$CREDENTIALS_DIRECTORY/keyring-pw\"'";
      Restart = "on-failure";
      RestartSec = 60;
    };
  };

  # Drops system generations older than two weeks, and what only they used.
  nix.gc = {
    automatic = true;
    dates = "03:30";
    options = "--delete-older-than 14d";
  };

  # User services whose units come from the packages.
  systemd.packages = [ pkgs.mpd pkgs.syncthing ];
  systemd.user.services.mpd.wantedBy = [ "default.target" ];
  systemd.user.services.syncthing.wantedBy = [ "default.target" ];

  # Persistent wezterm mux: the laptop attaches with `wezterm connect SSHMUX:elitedesk`,
  # and panes keep running after it disconnects.
  systemd.user.services.wezterm-mux-server = {
    description = "WezTerm multiplexer server";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${wezterm}/bin/wezterm-mux-server";
      Restart = "on-failure";
      # An OOM kill of one pane's process (a runaway test) must not stop the unit and
      # close every pane with it.
      OOMPolicy = "continue";
      # The X session imports these markers into the user manager, which makes
      # /etc/zshenv skip set-environment and leaves shells with the unit's bare PATH.
      UnsetEnvironment = [ "__NIXOS_SET_ENVIRONMENT_DONE" "__ETC_PROFILE_DONE" ];
    };
  };
  virtualisation.docker.enable = true;
  virtualisation.docker.package = pkgs.docker_29;

  environment.systemPackages = with pkgs; [
    git
    syncthing
    neovim
    wezterm
    rofi
    curl
    wget
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "eugene" ];
  };
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "25.11";
}
