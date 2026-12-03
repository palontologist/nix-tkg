{ nixTkgLib }:
{ config, lib, pkgs, ... }:
let
  cfg = config.boot.nixTkg;
in
{
  options.boot.nixTkg = {
    enable = lib.mkEnableOption "nix-tkg kernel presets (linux-tkg patches/config via Nix)";

    preset = lib.mkOption {
      type = lib.types.enum nixTkgLib.availablePresets;
      default = "eevdf";
      description = "linux-tkg preset to apply.";
    };

    kernelPackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.linux_latest;
      description = "Base kernel package to patch (e.g. pkgs.linux_latest, pkgs.linux_6_18).";
    };

    extraPatches = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      default = [ ];
      description = "Additional kernelPatches entries to append.";
    };

    extraStructuredConfig = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "Additional structuredExtraConfig attributes merged over the preset.";
    };
  };

  config = lib.mkIf cfg.enable {
    boot.kernelPackages = lib.mkDefault (nixTkgLib.mkKernelPackages {
      inherit pkgs;
      kernel = cfg.kernelPackage;
      preset = cfg.preset;
      extraPatches = cfg.extraPatches;
      extraStructuredConfig = cfg.extraStructuredConfig;
    });
  };
}
