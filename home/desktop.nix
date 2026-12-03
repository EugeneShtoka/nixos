{ pkgs, repoLink, ... }:

let
  # Theme collection the type-4 launchers build on (shared/ colors and fonts).
  rofi-themes = pkgs.fetchFromGitHub {
    owner = "adi1090x";
    repo = "rofi";
    rev = "512a585fff6da5b2a90e5948059b062516ddb2e7";
    hash = "sha256-iUX0Quae06tGd7gDgXZo1B3KYgPHU+ADPBrowHlv02A=";
  };
  filemanager1-common = pkgs.callPackage ../pkgs/filemanager1-common.nix { };
  yaziPlugin = owner: repo: rev: hash: pkgs.fetchFromGitHub { inherit owner repo rev hash; };
  rofiStyles = [ "style-9" "style-9-wide" "style-9-columns" "style-9-no-search" "style-9-narrow" "style-9-narrow-short" ];
in
{
  # LightDM's session wrapper sources ~/.xprofile before starting i3.
  home.file.".xprofile".source = repoLink "files/.xprofile";
  home.file.".icons".source = repoLink "files/.icons";

  xdg.configFile = {
    "i3".source = repoLink "files/.config/i3";
    "dunst".source = repoLink "files/.config/dunst";
    "wezterm".source = repoLink "files/.config/wezterm";
    "nvim".source = repoLink "files/.config/nvim";
    "xdg-desktop-portal-termfilechooser".source = repoLink "files/.config/xdg-desktop-portal-termfilechooser";
    "rimworld".source = repoLink "files/.config/rimworld";
    "kith/commands".source = repoLink "files/.config/kith/commands";

    # Only the tracked pieces: the rest of these dirs is app state (CopyQ settings,
    # Vivaldi's profile).
    "copyq/copyq-commands.ini".source = repoLink "files/.config/copyq/copyq-commands.ini";
    "copyq/themes/custom.ini".source = repoLink "files/.config/copyq/themes/custom.ini";
    "vivaldi/styles".source = repoLink "files/.config/vivaldi/styles";
    "vivaldi/uBlock-filters".source = repoLink "files/.config/vivaldi/uBlock-filters";

    "rofi/launchers/type-4/shared".source = "${rofi-themes}/files/launchers/type-4/shared";
    "rofi/colors".source = "${rofi-themes}/files/colors";

    "yazi/yazi.toml".source = repoLink "files/.config/yazi/yazi.toml";
    "yazi/keymap.toml".source = repoLink "files/.config/yazi/keymap.toml";
    "yazi/init.lua".source = repoLink "files/.config/yazi/init.lua";
    "yazi/plugins/folder-rules.yazi".source = repoLink "files/.config/yazi/plugins/folder-rules.yazi";
    "yazi/plugins/smart-enter.yazi".source = pkgs.yaziPlugins.smart-enter;
    "yazi/plugins/mime-ext.yazi".source = pkgs.yaziPlugins.mime-ext;
    "yazi/plugins/epub.yazi".source = yaziPlugin "mickmcq" "epub.yazi"
      "d528ba4a9a964ca01f1ba089477551e4451430dd" "sha256-NBeIydQGnMfC8OScZ4uRZrHNiV/9UMCB1FT4Yz+attA=";
    "yazi/plugins/ffmpeg-stats.yazi".source = yaziPlugin "grimandgreedy" "ffmpeg-stats.yazi"
      "d982bc737581d8fe8f1d254db9c15fcbe801017b" "sha256-HCCqzukHLtDujvESxNDNpP1EFRgSSKWibOeQN/OWsOA=";
    "yazi/plugins/office.yazi".source = yaziPlugin "macydnah" "office.yazi"
      "41ebef8be9dded98b5179e8af65be71b30a1ac4d" "sha256-QFto48D+Z8qHl7LHoDDprvr5mIJY8E7j37cUpRjKdNk=";
    "yazi/plugins/file-extra-metadata.yazi".source = yaziPlugin "boydaihungst" "file-extra-metadata.yazi"
      "98baba68b611a11636c1323d061f42d51e8f5e4f" "sha256-iPNMy/UGMNMyUg4zRC5X/J427bMM0UStixUNsNIu5zI=";

    # What the FileManager1 daemon (modules/packages.nix) runs for "show in folder".
    "org.freedesktop.FileManager1.common/config".text = ''
      cmd=${filemanager1-common}/share/org.freedesktop.FileManager1.common/yazi-wrapper.sh
    '';

    # "Universal" font family used by the rofi and dunst themes.
    "fontconfig/conf.d/50-universal.conf".text = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <alias>
          <family>Universal</family>
          <prefer>
            <family>Symbols Nerd Font</family>
            <family>Source Code Pro</family>
          </prefer>
        </alias>
      </fontconfig>
    '';
  } // builtins.listToAttrs (map (s: {
    name = "rofi/launchers/type-4/${s}.rasi";
    value.source = repoLink "files/.config/rofi/launchers/type-4/${s}.rasi";
  }) rofiStyles);

  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    theme = { name = "Adwaita-dark"; package = pkgs.gnome-themes-extra; };
    iconTheme = { name = "Adwaita"; package = pkgs.adwaita-icon-theme; };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };
  qt = {
    enable = true;
    style.name = "adwaita-dark";
  };
}
