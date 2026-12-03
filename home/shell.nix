{ config, pkgs, repoLink, ... }:

let
  home = config.home.homeDirectory;
  # git_super_status for the prompt (the zsh-git-prompt project's v0.6 shell port).
  zsh-git-prompt = pkgs.fetchFromGitHub {
    owner = "zsh-git-prompt";
    repo = "zsh-git-prompt";
    rev = "v0.6";
    hash = "sha256-F9tREogSVMfIcu0cFpWzF187C9pkVX+7jMVXI+uj28A=";
  };
in
{
  home.sessionVariables = {
    SCRIPTS_PATH = "${home}/.scripts";
    ICONS_PATH = "${home}/.icons";
    LOG_PATH = "${home}/.scripts.log";
    ZSHFN_PATH = "${home}/.zshfn";

    GAMES_DIR = "${home}/Games";
    DOWNLOAD_DIR = "${home}/Downloads";
    TORRENTS_DIR = "${home}/.config/torrents";
    MUSIC_PATH = "${home}/Music";
    MUSIC_GDRIVE_PATH = "Music";
    BOOKS_PATH = "${home}/Library";
    LIBRARY_GDRIVE_PATH = "Library";
    NOTES_PATH = "${home}/Notes";
    NOTES_GDRIVE_PATH = "Notes";
    DOCUMENTS_PATH = "${home}/Documents";
    DOCUMENTS_GDRIVE_PATH = "Documents";

    GIT_DEFAULT_BRANCH = "default_branch";
    GIT_DEFAULT_CATEGORY = "feature";

    TERMINAL = "wezterm";
    BROWSER = "vivaldi";
    EDITOR = "nvim";
    VISUAL = "nvim";
    KUBE_EDITOR = "nvim";

    # gnome-keyring's ssh agent (gcr-ssh-agent.socket).
    SSH_AUTH_SOCK = "\${XDG_RUNTIME_DIR}/gcr/ssh";
  };
  home.sessionPath = [ "${home}/.local/bin" "${home}/go/bin" ];

  home.file.".scripts".source = repoLink "scripts";
  home.file.".zshfn".source = repoLink "files/.zshfn";

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
      highlight = "fg=#e9f06d";
    };
    syntaxHighlighting.enable = true;
    history = {
      path = "${config.xdg.configHome}/zsh/.history";
      size = 10000;
      save = 10000;
      share = true;
      ignoreSpace = true;
      ignoreAllDups = true;
      saveNoDups = true;
    };
    plugins = [
      { name = "sudo"; src = "${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/sudo"; file = "sudo.plugin.zsh"; }
      { name = "dirhistory"; src = "${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/dirhistory"; file = "dirhistory.plugin.zsh"; }
      { name = "zsh-git-prompt"; src = zsh-git-prompt; file = "zshrc.sh"; }
    ];
    # Personal values (not in this repo) for every zsh, interactive or not.
    envExtra = ''
      [[ -f ~/.config/private/env.sh ]] && source ~/.config/private/env.sh
    '';
    # The rest of the old .zshrc, kept as a file so it stays live-editable.
    initContent = ''
      source ${home}/dev/nixos/home/files/zshrc.zsh
    '';
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    flags = [ "--disable-up-arrow" ];
  };

  programs.git = {
    enable = true;
    # Name and email come from the private include; ~/dev/work repos add the work identity.
    includes = [
      { path = "~/.config/private/git/config"; }
      { condition = "gitdir/i:~/dev/work/"; path = "~/dev/work/.gitconfig"; }
    ];
    settings = {
      init.defaultBranch = "main";
      core.editor = "nvim";
      push.autoSetupRemote = true;
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Hosts and keys are personal: kept out of the repo.
    includes = [ "~/.config/private/ssh/config" ];
    matchBlocks."*".addKeysToAgent = "yes";
  };
}
