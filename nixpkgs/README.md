# nixpkgs linux-tkg draft

Draft files for a possible native nixpkgs kernel variant based on linux-tkg patches.

## Files

- `pkgs/os-specific/linux/kernel/linux-tkg.nix` — draft `buildLinux`-based kernel definition
- `linux-kernels.nix.snippet` — where to wire it in `pkgs/top-level/linux-kernels.nix`

## Coverage vs linux-tkg

| tkg option | Native nixpkgs draft status |
|---|---|
| EEVDF baseline | Yes (mainline) |
| BORE | Drafted as variant/patch preset |
| EEVDF+tkg glitched additions | Drafted as variant/patch preset |
| NTsync/futex config | Yes via `structuredExtraConfig` |
| Preemption/HZ/desktop config | Yes via `structuredExtraConfig` |
| CPU optimizations (`-march=native`, CPU family) | Possible via kernel config/build flags, but needs careful nixpkgs policy (generic binaries/caches) |
| LTO/Clang | Possible with `buildLinux` LLVM stdenv/args, but non-trivial to maintain |
| PGO/AutoFDO/BOLT | Technically possible but high maintenance/cost; unlikely as default nixpkgs variant |
| Full `customization.cfg` parity | Not realistic for initial nixpkgs PR; better as presets + external flake for full matrix |

## Before opening a nixpkgs PR

1. Replace placeholder hashes/rev with real pinned values.
2. Add a committed maintainer.
3. Build/test on `x86_64-linux` (and consider aarch64 or mark broken appropriately).
4. Confirm patch applicability for the selected kernel version.
5. Discuss scope with nixpkgs maintainers - they may prefer external flake/docs over a new kernel variant.
