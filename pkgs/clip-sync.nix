{ buildGo126Module, fetchFromGitHub }:

# Clipboard sync daemon shared with the Arch laptop (github.com/EugeneShtoka/clip-sync).
# Its config stays per-device in ~/.config/clip-sync/config.toml.
buildGo126Module {
  pname = "clip-sync";
  version = "0-unstable-2026-05-04";

  src = fetchFromGitHub {
    owner = "EugeneShtoka";
    repo = "clip-sync";
    rev = "41867f209a949ba1d8ef2770d544b0d395cb109f";
    hash = "sha256-9UOUYSoeB5QkTY+rBOdBgSfv1Krf1m5AsVWI348blgo=";
  };

  vendorHash = "sha256-Upjt0Q2G6x5vGf0bG0TS9uWrHBow8/cQsZexhMgVb2I=";

  meta.mainProgram = "clip-sync";
}
