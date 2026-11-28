{
  description = "teleport.vim: navigate faster with frecency";

  inputs = {
    systems.url = "github:nix-systems/default";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
    }:

    let
      inherit (nixpkgs) lib;

      eachSystem = lib.flip lib.mapAttrs (
        lib.genAttrs (import systems) (system: nixpkgs.legacyPackages.${system})
      );

      package = pkgs: pkgs.callPackage ./package.nix { version = self.shortRev or "dirty"; };
    in

    {
      overlays.default = final: prev: {
        vimPlugins = prev.vimPlugins.extend (_: _: { teleport-vim = package final; });
      };

      packages = eachSystem (
        _: pkgs: rec {
          default = teleport-vim;
          teleport-vim = package pkgs;
        }
      );

      devShells = eachSystem (
        _: pkgs: {
          default = pkgs.mkShell {
            packages = [
              pkgs.nixfmt
              pkgs.prettier
              pkgs.treefmt
            ];
          };
        }
      );
    };
}
