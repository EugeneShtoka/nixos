{ ... }:

# Third-party code assumes an FHS layout: scripts in other people's repos use
# #!/bin/bash, and prebuilt binaries (e.g. LSPs that neovim's mason downloads)
# expect a dynamic loader. Our own scripts and configs don't rely on either.
{
  # /usr/bin/<anything> and /bin/<anything> resolve through the caller's PATH.
  services.envfs.enable = true;

  # Prebuilt binaries need a dynamic loader.
  programs.nix-ld.enable = true;
}
