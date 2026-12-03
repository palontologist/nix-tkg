{ lib, tkgSrc }:
let
  # Known tkg patch filenames. This is intentionally small/MVP.
  # Names map to files under linux-tkg-patches/<major.minor>/.
  knownPatches = {
    bore = "0001-bore.patch";
    glitched-cfs = "0003-glitched-cfs.patch";
    glitched-eevdf-additions = "0003-glitched-eevdf-additions.patch";
    glitched-base = "0003-glitched-base.patch";
    acs-overrides = "0006-add-acs-overrides_iommu.patch";
    prjc = "0009-prjc.patch";
    misc-additions = "0012-misc-additions.patch";
    openrgb = "0014-OpenRGB.patch";
  };

  patchPath = kernelMajorMinor: file:
    "${tkgSrc}/linux-tkg-patches/${kernelMajorMinor}/${file}";

  resolvePatch = { kernelMajorMinor, name }:
    let
      file = knownPatches.${name} or (throw "nix-tkg: unknown patch name '${name}'. Known: ${builtins.concatStringsSep ", " (builtins.attrNames knownPatches)}");
      path = patchPath kernelMajorMinor file;
    in
    if builtins.pathExists path then
      {
        inherit name;
        patch = path;
      }
    else
      throw "nix-tkg: patch '${name}' (${file}) not found for kernel ${kernelMajorMinor} in ${tkgSrc}";

  resolvePatches = { kernelMajorMinor, patchNames }:
    map (name: resolvePatch { inherit kernelMajorMinor name; }) patchNames;

  availablePatchNames = kernelMajorMinor:
    builtins.filter (name: builtins.pathExists (patchPath kernelMajorMinor knownPatches.${name}))
      (builtins.attrNames knownPatches);
in
{
  inherit knownPatches resolvePatch resolvePatches availablePatchNames;
}
