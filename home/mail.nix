{ config, pkgs, repoLink, ... }:

# neomutt over a lieer/notmuch Gmail mirror. The account file, notmuch and
# goimapnotify configs name the mailbox, so they stay in ~/.config/private and
# ~/.config/{notmuch,goimapnotify} (untracked); only the shared setup is here.
let
  mutt-oauth2 = "${pkgs.neomutt}/share/neomutt/oauth2/mutt_oauth2.py";
in
{
  home.sessionVariables.MUTT_OAUTH2 = mutt-oauth2;

  xdg.configFile = {
    "neomutt/muttrc".source = repoLink "files/.config/neomutt/muttrc";
    "neomutt/cobalt2.muttrc".source = repoLink "files/.config/neomutt/cobalt2.muttrc";
    "neomutt/mailcap".source = repoLink "files/.config/neomutt/mailcap";
  };

  # Decrypts the OAuth token mutt_oauth2.py keeps in ~/.cache/mutt_oauth2.
  programs.gpg.enable = true;
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-gnome3;
  };

  # IMAP IDLE on Gmail: new mail runs gmi-pull.sh (lieer pull + notification).
  systemd.user.services.goimapnotify = {
    Unit.Description = "IMAP IDLE notifier for the Gmail mirror";
    Unit.After = [ "network-online.target" ];
    Service = {
      ExecStart = "${pkgs.goimapnotify}/bin/goimapnotify -conf ${config.xdg.configHome}/goimapnotify/goimapnotify.json";
      Restart = "always";
      RestartSec = 30;
      Environment = [
        "MUTT_OAUTH2=${mutt-oauth2}"
        "SCRIPTS_PATH=${config.home.homeDirectory}/.scripts"
        "PATH=${pkgs.lib.makeBinPath (with pkgs; [ python3 gnupg coreutils lieer notmuch libnotify ])}:/run/current-system/sw/bin"
      ];
    };
    Install.WantedBy = [ "default.target" ];
  };
}
