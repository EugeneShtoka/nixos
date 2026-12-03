{
  description = "NixOS config for elitedesk, with home-manager for eugene";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    # Tracks claude-code (and only claude-code) on unstable; 25.11 lags by many releases.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Same commit as the laptop's Arch wezterm: the mux protocol needs both ends to match.
    wezterm.url = "github:wez/wezterm/76b606ec597a3c0263fa60321548637451c0a547?dir=nix";
    # Own chat client (kith, kithd, kith-mcp); builds against its own nixpkgs pin.
    kith.url = "github:EugeneShtoka/kith";
    # Hirdman's source, main as of the lock; `nix flake update hirdman` takes the latest.
    hirdman = {
      url = "github:EugeneShtoka/hirdman";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, wezterm, kith, hirdman, home-manager, ... }:
    let
      system = "x86_64-linux";
      # legacyPackages uses default config, which rejects unfree; re-import with allowUnfree.
      unstablePkgs = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      nixosConfigurations.elitedesk = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          wezterm = wezterm.packages.${system}.default;
          claude-code = unstablePkgs.claude-code;
          inherit kith;
          hirdman-src = hirdman;
        };
        modules = [
          ./hosts/elitedesk/hardware-configuration.nix
          ./hosts/elitedesk/configuration.nix
          ./modules/fhs-compat.nix
          ./modules/packages.nix
          ./modules/user-state.nix
          ./modules/user-services.nix
          ./modules/olivetin.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.eugene = import ./home/eugene.nix;
            # Existing dotfiles in ~ are moved aside instead of failing the switch.
            home-manager.backupFileExtension = "pre-hm";
          }
        ];
      };
    };
}
