{ pkgs, wezterm, claude-code, ... }:

# System-wide packages for elitedesk. Packages that NixOS or home-manager options
# provide (steam, gnupg, zsh plugins, fzf, ...) are configured there instead.
let
  filemanager1-common = pkgs.callPackage ../pkgs/filemanager1-common.nix { };
in
{
  environment.systemPackages = with pkgs; [
    # Shell & CLI
    zsh-autosuggestions zsh-syntax-highlighting oh-my-zsh
    atuin bc bottom eza fzf gdu htop jq ripgrep zoxide yazi
    file lsof pciutils usbutils unzip zip _7zz upx
    inotify-tools sysstat smartmontools lm_sensors fio
    w3m lynx urlscan html-tidy websocat wget curl
    sshpass proxychains-ng putty netcat
    bind ethtool iw tcpdump
    dosfstools exfatprogs efibootmgr

    # Dev
    git gh gitleaks lazygit lazydocker meld
    go_1_26 rustup clang cmake gcc gnumake pkg-config
    nodejs_24 (pnpm.override { nodejs = nodejs_24; }) (yarn.override { nodejs = nodejs_24; }) (python3.withPackages (ps: [ ps.jeepney ])) python3Packages.secretstorage python3Packages.cryptography
    shfmt hugo terraform sops
    llama-cpp gemini-cli
    claude-code # the flake's unstable override: lexical args win over `with pkgs`

    # Cloud / k8s
    awscli2 ssm-session-manager-plugin eksctl kubectl kubie k9s redli docker-compose
    wireguard-tools # TipMaster VPN; EKS is private-only since 2026-12-08

    # Desktop (i3)
    i3blocks i3lock i3status dmenu rofi dunst libnotify feh maim
    xclip xdotool xev xorg.xinit xrandr xsetroot xss-lock xorg.xkill
    copyq dex keynav zenity playerctl pavucontrol
    xdg-utils filemanager1-common
    wezterm # the flake's pinned build: lexical args win over `with pkgs`

    # Mail & messaging
    neomutt notmuch lieer goimapnotify iamb
    element-desktop slack zoom-us

    # Media
    mpd mpc rmpc mpv mpvScripts.mpris yt-dlp picard id3v2 monkeysAudio shntool
    musescore pinta qbittorrent

    # Apps
    anki bitwarden-cli foliate obsidian libreoffice-fresh
    vivaldi vivaldi-ffmpeg-codecs postman ticker rclone

    # Virtualisation & games
    qemu wine winetricks lutris steamcmd

    # Audio clients (pactl/paplay) for the volume and screenshot scripts;
    # the server is pipewire-pulse.
    pulseaudio sound-theme-freedesktop

    # Script dependencies
    libsecret # secret-tool: Matrix, Gemini, kith meet/zoom tokens
    msmtp ffmpeg wmctrl

    # Misc
    ghostscript libva-utils
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.symbols-only
    noto-fonts-color-emoji
    font-awesome
    source-code-pro
    culmus
  ];

  programs.steam.enable = true;
  # Beyond All Reason and other games ship as AppImages.
  programs.appimage = { enable = true; binfmt = true; };

  # File chooser: yazi through termfilechooser.
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-gtk xdg-desktop-portal-termfilechooser ];
    config.common = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
  };

  # FileManager1 via yazi ("open containing folder" from browsers etc.).
  systemd.user.services.filemanager1-common = {
    description = "Custom implementation of org.freedesktop.Filemanager1";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "dbus";
      BusName = "org.freedesktop.FileManager1";
      ExecStart = "${filemanager1-common}/lib/org.freedesktop.FileManager1.common/file_manager_dbus";
      # D-Bus activation starts it outside the X session's environment.
      Environment = [ "DISPLAY=:0" "XAUTHORITY=/home/eugene/.Xauthority" ];
    };
  };

  # Notifications: dunst, activated over D-Bus.
  services.dbus.packages = [ pkgs.dunst ];
}
