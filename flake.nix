{
  description = "Nix-native helpers for consuming Frogging-Family/linux-tkg patches and presets";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    linux-tkg = {
      url = "github:Frogging-Family/linux-tkg";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, linux-tkg }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      lib = import ./lib {
        inherit (nixpkgs) lib;
        tkgSrc = linux-tkg;
      };
    in
    {
      inherit lib;

      overlays.default = final: prev: {
        nix-tkg = lib;
      };

      nixosModules.default = import ./modules/nixos.nix { nixTkgLib = lib; };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);

      checks = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          lib-eval = pkgs.runCommand "nix-tkg-lib-eval" { } ''
            echo ${builtins.concatStringsSep "," lib.availablePresets} > $out
          '';
        });
    };
}
