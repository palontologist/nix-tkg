{ lib, tkgSrc }:
let
  patches = import ./patches.nix { inherit lib tkgSrc; };
  presets = import ./presets.nix { inherit lib patches; };

  kernelVersion = kernel:
    kernel.version or (throw "nix-tkg: kernel must have a `version` attribute");

  majorMinor = version:
    let
      parts = lib.splitString "." version;
      major = builtins.elemAt parts 0;
      minor = builtins.elemAt parts 1;
    in "${major}.${minor}";

  mkKernel = { pkgs, kernel, preset ? "eevdf", extraPatches ? [ ], extraStructuredConfig ? { } }:
    let
      version = kernelVersion kernel;
      mm = majorMinor version;
      presetDef = presets.getPreset preset;
      patchList = patches.resolvePatches {
        kernelMajorMinor = mm;
        patchNames = presetDef.patches;
      } ++ extraPatches;
      config = lib.recursiveUpdate presetDef.structuredExtraConfig extraStructuredConfig;
    in
    kernel.override {
      kernelPatches = (kernel.kernelPatches or [ ]) ++ patchList;
      structuredExtraConfig = (kernel.structuredExtraConfig or { }) // config;
    };

  mkKernelPackages = { pkgs, kernel, preset ? "eevdf", extraPatches ? [ ], extraStructuredConfig ? { } }:
    pkgs.linuxPackagesFor (mkKernel { inherit pkgs kernel preset extraPatches extraStructuredConfig; });
in
{
  inherit mkKernel mkKernelPackages majorMinor;
  inherit (patches) resolvePatch resolvePatches availablePatchNames;
  inherit (presets) presets getPreset availablePresets;
}
