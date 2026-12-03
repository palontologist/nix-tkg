# Example NixOS usage for nix-tkg
{ pkgs, inputs, ... }:
{
  imports = [ inputs.nix-tkg.nixosModules.default ];

  boot.nixTkg = {
    enable = true;
    preset = "bore"; # eevdf | bore | eevdf-tkg
    kernelPackage = pkgs.linux_latest;
    # extraStructuredConfig = { PREEMPT = lib.mkForce true; };
  };

  # For a safer rollout, prefer a specialisation instead of replacing your default kernel:
  # specialisation.tkg-bore.configuration = {
  #   boot.nixTkg.enable = true;
  #   boot.nixTkg.preset = "bore";
  # };
}
