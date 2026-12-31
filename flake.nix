{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    llm-agents.url = "github:numtide/llm-agents.nix";
    muxwm.url = "github:dlm/muxwm";
    bivouac.url = "github:dlm/bivouac";
    # pinned to a release; to upgrade, change the tag and run `nix flake update pyrepos`
    pyrepos = {
      url = "github:dlm/pyrepos/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # pinned to match the Mac's GitHub release build; peers must run the same release
    lan-mouse.url = "github:feschber/lan-mouse/v0.11.0";
    haplab.url = "path:./packages/haplab";
    wavebox = {
      url = "path:./packages/wavebox";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    key-safe = {
      url = "git+ssh://git@github.com/dlm/key-safe.git";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations.petrillo = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/petrillo/configuration.nix
          inputs.home-manager.nixosModules.default
          inputs.nix-flatpak.nixosModules.nix-flatpak
          inputs.bivouac.nixosModules.default
        ];
      };

      nixosConfigurations.zbornak = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/zbornak/configuration.nix
          inputs.home-manager.nixosModules.default
          inputs.nix-flatpak.nixosModules.nix-flatpak
        ];
      };
    };
}
