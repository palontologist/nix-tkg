{ lib, patches }:
let
  # MVP presets. These mirror common linux-tkg choices, but are intentionally
  # conservative. Always verify patch compatibility for your kernel version.
  presets = {
    # Stock EEVDF scheduler (mainline 6.6+). No tkg scheduler patches.
    eevdf = {
      description = "Mainline EEVDF scheduler with light desktop-friendly config tweaks.";
      patches = [ ];
      structuredExtraConfig = {
        PREEMPT_VOLUNTARY = lib.mkForce true;
      };
    };

    # BORE on top of EEVDF-era kernels. Matches linux-tkg behavior for recent kernels:
    # bore patch + glitched-cfs. (glitched-eevdf-additions is used by eevdf path in tkg,
    # not bore; see linux-tkg-config/prepare.)
    bore = {
      description = "BORE scheduler patch (linux-tkg 0001-bore + 0003-glitched-cfs) for recent kernels.";
      patches = [ "bore" "glitched-cfs" ];
      structuredExtraConfig = {
        PREEMPT_VOLUNTARY = lib.mkForce true;
      };
    };

    # EEVDF with tkg's glitched additions/cfs patches (for kernels where tkg applies them).
    eevdf-tkg = {
      description = "EEVDF with linux-tkg glitched EEVDF additions + glitched CFS patches.";
      patches = [ "glitched-eevdf-additions" "glitched-cfs" ];
      structuredExtraConfig = {
        PREEMPT_VOLUNTARY = lib.mkForce true;
      };
    };
  };

  getPreset = name:
    presets.${name} or (throw "nix-tkg: unknown preset '${name}'. Available: ${builtins.concatStringsSep ", " (builtins.attrNames presets)}");

  availablePresets = builtins.attrNames presets;
in
{
  inherit presets getPreset availablePresets;
}
