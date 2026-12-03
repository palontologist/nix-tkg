# nix-tkg

Nix-native helpers for consuming [Frogging-Family/linux-tkg](https://github.com/Frogging-Family/linux-tkg) patches and presets on NixOS.

linux-tkg is an interactive kernel build/patch workflow (Arch/DEB/RPM/Generic/Gentoo). NixOS is declarative. `nix-tkg` bridges that gap by exposing linux-tkg patches and small presets as Nix-native `kernelPatches` + `structuredExtraConfig`.

> Status: MVP / experimental. It does **not** implement full `customization.cfg` parity. Patch sets are version-sensitive; always test with a separate boot entry/specialisation.

## Why

- linux-tkg has curated gaming/desktop/perf patches, but no NixOS installer/flake.
- NixOS can already build custom kernels via `pkgs.linux_*.override` / `linuxPackagesFor`.
- `nix-tkg` makes the tkg patch selection declarative and reproducible.

## Quick start (flake)

Add the input:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-tkg.url = "github:<you>/nix-tkg"; # or path:/...
  };
}
```

Use the NixOS module:

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.nix-tkg.nixosModules.default ];

  boot.nixTkg = {
    enable = true;
    preset = "bore";          # eevdf | bore | eevdf-tkg
    kernelPackage = pkgs.linux_latest;
  };
}
```

Or use the library directly:

```nix
{ inputs, pkgs, lib, ... }:
let
  kernel = inputs.nix-tkg.lib.mkKernel {
    inherit pkgs;
    kernel = pkgs.linux_latest;
    preset = "bore";
  };
in
{
  boot.kernelPackages = pkgs.linuxPackagesFor kernel;
}
```

## Available MVP presets

| Preset | Patches | Notes |
|---|---|---|
| `eevdf` | none | Mainline EEVDF baseline; light config tweaks |
| `bore` | `0001-bore.patch`, `0003-glitched-cfs.patch` | Mirrors recent-kernel linux-tkg BORE path (MVP) |
| `eevdf-tkg` | `0003-glitched-eevdf-additions.patch`, `0003-glitched-cfs.patch` | Mirrors recent-kernel linux-tkg EEVDF+tkg additions path (MVP) |

Available patch names (when present for the selected kernel major.minor): `bore`, `glitched-cfs`, `glitched-eevdf-additions`, `glitched-base`, `acs-overrides`, `prjc`, `misc-additions`, `openrgb`.

## Safety / rollout

Use a NixOS specialisation or keep your old generation bootable:

```nix
specialisation.tkg-bore.configuration = {
  boot.nixTkg.enable = true;
  boot.nixTkg.preset = "bore";
};
```

If your system is security-hardened (lockdown, BPF hardening, `perf_event_paranoid`, mitigations), benchmark perf/gaming kernels separately from your hardened default.

## Scope

Implemented:
- Flake with linux-tkg as a pinned non-flake input
- Small patch resolver by kernel `major.minor`
- Small preset library
- Minimal NixOS module

Not yet implemented:
- Full `customization.cfg` parity
- Automatic kernel-version patch matrix for all tkg options
- CPU optimization / LTO / PGO / BOLT presets
- CI build matrix + Cachix
- Upstream machine-readable patch manifest

## Contributing

Good next steps:
1. Add version-aware patch manifests (preferably upstream in linux-tkg).
2. Expand tested presets for specific kernel versions (6.12, 6.18, latest).
3. Add CI that builds selected kernel+preset combinations.
4. Map more `customization.cfg` options to `structuredExtraConfig`.
5. Open an upstream linux-tkg discussion proposing Nix-native export/flake support.

## Licenses

- Nix code in this repo: MIT (unless noted otherwise).
- linux-tkg patches/configs are sourced from [Frogging-Family/linux-tkg](https://github.com/Frogging-Family/linux-tkg) and retain their upstream licenses (see linux-tkg; discussion #887 indicates most patches GPL-2.0, Project C GPL-3.0, scripts public domain at time of comment).
