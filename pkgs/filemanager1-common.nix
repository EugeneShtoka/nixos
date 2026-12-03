{ stdenv, fetchFromGitHub, meson, ninja, pkg-config, dbus, systemd }:

# org.freedesktop.FileManager1 implemented by a terminal file manager (yazi),
# run as a systemd user service.
stdenv.mkDerivation {
  pname = "filemanager1-common";
  version = "r9.7f51612";

  src = fetchFromGitHub {
    owner = "boydaihungst";
    repo = "org.freedesktop.FileManager1.common";
    rev = "7f516129ac71be409dc415421859de68c1a2ed0e";
    hash = "sha256-FCmNqz8JaP6XUaJOoWw5Lfls3ThdY+Yv2kRdk8XIRic=";
  };

  nativeBuildInputs = [ meson ninja pkg-config ];
  buildInputs = [ dbus systemd ];

  # The daemon reads ~/.config/org.freedesktop.FileManager1.common/config, which
  # home-manager points at the yazi wrapper below (patched for PATH and wezterm).
  installPhase = ''
    runHook preInstall
    install -Dm755 file_manager_dbus $out/lib/org.freedesktop.FileManager1.common/file_manager_dbus
    install -Dm755 $src/config/yazi-wrapper.sh $out/share/org.freedesktop.FileManager1.common/yazi-wrapper.sh
    substituteInPlace $out/share/org.freedesktop.FileManager1.common/yazi-wrapper.sh \
      --replace-fail 'cmd="/usr/bin/yazi"' 'cmd="yazi"' \
      --replace-fail '/usr/bin/kitty --class yazi' 'wezterm start --always-new-process'
    runHook postInstall
  '';
}
