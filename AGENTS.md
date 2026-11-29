# Project instructions

Freyja.nix is a dendritic NixOS flake for one host, Muramasa, on nixpkgs unstable.

## Layout

- `flake.nix` declares the inputs and passes `modules/` to flake-parts and import-tree.
- `modules/features/` holds one concern per directory. `modules/attrs/` bundles features. `modules/system/` holds base configuration. `modules/hosts/Muramasa/` holds the host preset.
- `hosts/Muramasa/hardware-configuration.nix` is machine specific. Keep it outside `modules/` because import-tree would load it as a flake module. Push the real hardware config to `main` before installing, because the update units build from the remote flake.
- `flake.lock` is committed. Do not run `nix flake update` unless you also run CI and open a pull request for the result.

## Rules

- Add a feature as `modules/features/<name>/default.nix` with one `flake.nixosModules.<name>` export. Bundle features in `modules/attrs/`. Compose bundles in the host with `with self.nixosModules;`.
- Flatpaks are declared in `modules/features/flatpak/default.nix`; keep Flathub when adding remotes by using `lib.mkOptionDefault`. Each app is pinned to an OSTree commit, and `renovate.json` manages those pins. Do not enable `nix-flatpak` auto updates.
- Gaming settings live in `modules/attrs/gaming/` and `modules/features/steam/`. GameMode is intentionally off.
- Do not add passwords, secrets, or sops. User `quinn` has no password in this repo. Set the password at install time.
- Keep `nixpkgs.url` on nixos-unstable. Keep `inputs.nixpkgs.follows = "nixpkgs"` on every input that carries nixpkgs.
- Use `boot.kernelPackages.nvidiaPackages.latest` with `hardware.nvidia.open = true`.
- Update units run `nixos-rebuild switch --flake github:HuntedRaven7/Freyja.nix#Muramasa`. Do not use `--upgrade`, `nixos-rebuild boot`, or a reboot in an update unit.
- Pin every workflow `uses:` to a 40-character SHA. Do not use a tag.
- Give every workflow a concurrency group keyed on workflow and ref with `cancel-in-progress: true`, so a new push stops the old run.
- zizmor audits workflows in `check-quality.yml`. Keep it non-blocking until it stays clean, then make it required.
- CI does not upload the built system. It scans the CycloneDX SBOM of the NixOS closure only. Flatpaks are outside that SBOM and update weekly from their remotes unless pinned with a `commit` value.
- Security issues use `security-summary`, `security-finding`, `security-keep`, and `security`. Add `security-keep` by hand only.
- Do not commit `result`, `.direnv/`, `todo.md`, or `.audit/`.

## Verification

- Format Nix with `alejandra` before committing. Use `nix run nixpkgs#alejandra -- .` when nix is available.
- Check scripts with `node --check scripts/*.mjs` and run `node scripts/check-pinned-actions.mjs`.
- The real gate is the pull request workflows: `nix flake check`, `alejandra --check`, the system build, and the SBOM scan. Do not claim a local build unless you ran it.

## Skills

- `freyja-nixos-module`: add or change a NixOS module.
- `freyja-ci`: change workflows or the issue reporter.
- `freyja-verify-and-install`: verify a change or install Muramasa.
