{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  buildLinux,
  variant,
  ...
}@args:

let
  mkKernelOverride = lib.mkOverride 90;

  # linux-tkg is a patch/config set applied on top of mainline kernels.
  # Pin both kernel source and linux-tkg patch source for reproducibility.
  variants = {
    # BORE scheduler + linux-tkg glitched CFS patches (recent kernels)
    bore = {
      kernelVersion = "6.18.2";
      kernelHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # replace with real hash
      tkgRev = "0232433"; # replace with pinned linux-tkg commit
      tkgHash = "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB="; # replace with real hash
      presetPatches = [
        "0001-bore.patch"
        "0003-glitched-cfs.patch"
      ];
      description = "Linux kernel with linux-tkg BORE scheduler patches";
    };

    # EEVDF with linux-tkg glitched additions (recent kernels)
    eevdf = {
      kernelVersion = "6.18.2";
      kernelHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # replace with real hash
      tkgRev = "0232433";
      tkgHash = "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=";
      presetPatches = [
        "0003-glitched-eevdf-additions.patch"
        "0003-glitched-cfs.patch"
      ];
      description = "Linux kernel with linux-tkg EEVDF glitched additions";
    };
  };

  tkgKernelsFor =
    { kernelVersion, kernelHash, tkgRev, tkgHash, presetPatches, description }:
    let
      mm = lib.versions.majorMinor kernelVersion;
      tkgSrc = fetchFromGitHub {
        owner = "Frogging-Family";
        repo = "linux-tkg";
        rev = tkgRev;
        hash = tkgHash;
      };
      patchPath = name: "${tkgSrc}/linux-tkg-patches/${mm}/${name}";
    in
    buildLinux (
      args
      // rec {
        version = kernelVersion;
        pname = "linux-tkg-${variant}";
        modDirVersion = lib.versions.pad 3 version;

        src = fetchurl {
          url = "mirror://kernel/linux/kernel/v${lib.versions.major version}.x/linux-${version}.tar.xz";
          hash = kernelHash;
        };

        kernelPatches = (args.kernelPatches or [ ]) ++ map (name: {
          inherit name;
          patch = patchPath name;
        }) presetPatches;

        # Conservative desktop/gaming-oriented defaults inspired by linux-tkg.
        # Users can override via boot.kernelPatches / structuredExtraConfig.
        structuredExtraConfig = with lib.kernel; {
          PREEMPT = mkKernelOverride yes;
          PREEMPT_VOLUNTARY = mkKernelOverride no;

          HZ = freeform "1000";
          HZ_1000 = yes;
          HZ_250 = mkKernelOverride no;

          # NT synchronization primitive emulation (Wine/Proton)
          NTSYNC = lib.mkDefault yes;

          # Futex for Wine/Proton fsync where relevant
          FUTEX = yes;
          FUTEX_PI = yes;

          # BBR TCP congestion control (optional, commonly desired)
          TCP_CONG_BBR = lib.mkDefault yes;
          DEFAULT_BBR = lib.mkDefault yes;
        };

        extraMeta = {
          branch = mm;
          maintainers = with lib.maintainers; [ ]; # add maintainer handle
          description = description;
          broken = stdenv.hostPlatform.isAarch64;
        };
      }
      // (args.argsOverride or { })
    );
in
tkgKernelsFor variants.${variant}
