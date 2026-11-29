---
name: Freyja NixOS module
description: Add, rename, or change a NixOS module in the Freyja.nix dendritic flake.
---

Read `AGENTS.md` and `modules/hosts/Muramasa/default.nix` before editing.

## Data shape

Each Nix file exports one `flake.nixosModules.<name>`. `features/` holds one concern per directory, `attrs/` bundles other modules, `system/` holds base configuration, and `hosts/` holds machine presets. The host composes exports with `with self.nixosModules;`.

## Add a feature

1. Create `modules/features/<name>/default.nix`.
2. Export `flake.nixosModules.<name>` as a NixOS module function. Request `pkgs` or `config` inside that function. flake-parts only provides `pkgs` in `perSystem`.
3. Add the export to the matching bundle under `modules/attrs/`. Do not add leaf features to the host directly.
4. Keep the hardware configuration in `hosts/Muramasa/`. Never import it from `modules/`, because import-tree would load it as a flake module.
5. Keep `inputs.nixpkgs.follows = "nixpkgs"` when a new input carries nixpkgs.

## Change an existing module

Find the single owner of the setting before editing. User identity lives in `modules/system/user/`. NVIDIA lives in `modules/system/drivers/`. Update units live in `modules/system/update/`. Flatpak remotes and packages live in `modules/features/flatpak/`. Each app has a `commit` pin and a Renovate comment; `renovate.json` owns updates. Gaming settings live in `modules/attrs/gaming/` and `modules/features/steam/`. Do not duplicate a setting in a feature module.

Do not add a password or secret anywhere. Do not add `--upgrade`, `nixos-rebuild boot`, or a reboot to an update unit.

## Verify

1. Run `nix run nixpkgs#alejandra -- .` when nix is available, then `nix run nixpkgs#alejandra -- --check .`.
2. Run `nix flake check` when nix is available.
3. Report CI results from `gh pr checks <number>`. CI is the gate when nix is not installed locally.
