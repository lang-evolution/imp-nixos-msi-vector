{
  description = "MSI Vector Intel/Nvidia - Minimal Impermanent NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      nixosConfigurations.vector = nixpkgs.lib.nixosSystem {
        system = system;
        pkgs = pkgs;
        modules = [
          ./vector.nix
        ];
      };
    };
}
