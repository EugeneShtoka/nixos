{ buildGo126Module, git, src }:

# Hirdman: the daily brief as a task board; its buttons open an interactive Claude Code
# session on a task (reply, clarify, act). github.com/EugeneShtoka/hirdman
# src is the flake's hirdman input: main as of flake.lock.
buildGo126Module {
  pname = "hirdman";
  version = "0-unstable-${src.shortRev}";
  inherit src;

  vendorHash = "sha256-3E3Ru/XlLLnhRZH1yjYvyOoWhZDWwOab+6pGsf2pfmU=";

  # The worktree-cleanup tests run git.
  nativeCheckInputs = [ git ];

  meta.mainProgram = "hirdman";
}
