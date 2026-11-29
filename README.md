# Freyja.nix

NixOS flake for one machine, Muramasa. The module tree follows the dendritic pattern from [voidarc/nixos](https://git.voidarc.co.uk/voidarc/nixos/src/branch/dendritic/): `features/` holds one concern per directory, `attrs/` bundles features, `system/` holds base configuration, and `hosts/` defines machine presets.

## Layout

```text
flake.nix
modules/
  parts.nix              supported systems
  sbom.nix               CycloneDX SBOM output for CI
  features/              one module per application or service
  attrs/                 bundles of other modules
  system/                boot, user, drivers, updates
  hosts/Muramasa/        example hardware configuration for the host
```

`hosts/` sits outside `modules/` because `import-tree` imports every `.nix` file under `modules/` as a flake module. A generated hardware configuration belongs in `hosts/`.

Every module exports `flake.nixosModules.<name>`. The host composes those exports with `with self.nixosModules;`.

## Build and switch

From a checkout of this repository, run:

```sh
sudo nixos-rebuild switch --flake .#Muramasa
```

The flake is pure. The hardware configuration is committed under `hosts/Muramasa/`, so the command needs no `--impure`.

## First install

1. Boot the NixOS installer and mount your target filesystems.
2. Generate the real hardware configuration with `nixos-generate-config --show-hardware-config`.
3. Replace `hosts/Muramasa/hardware-configuration.nix` with that output. The committed file is an example and does not describe your disks.
4. Commit and push that replacement to `main`. The boot unit and the timer build from `github:HuntedRaven7/Freyja.nix`, so a local-only edit is replaced by the example on the first boot.
5. Install with `nixos-install --flake github:HuntedRaven7/Freyja.nix#Muramasa`.
6. Enter the installed system with `nixos-enter` and set the account password with `passwd quinn`.

The repository contains no password and no secrets. Provision the password at install time.

## How updates reach the machine

Muramasa has a boot unit and a systemd timer at 03:00. Both run `nixos-rebuild switch --flake github:HuntedRaven7/Freyja.nix#Muramasa`. Neither unit reboots the machine. They use the committed `flake.lock`, so the machine runs the revision that passed CI.

A weekly workflow opens a pull request to update `flake.lock`. Renovate opens pull requests for Flatpak pins and workflow actions. Review and merge those pull requests to move the machine to newer inputs.

## CI

| Workflow | Trigger | Job |
| --- | --- | --- |
| `build-scan.yml` | push to main, pull request, manual | Build the system, generate a CycloneDX SBOM, scan it with Trivy, report findings as issues |
| `check-quality.yml` | push to main, pull request, manual | `nix flake check`, `alejandra --check`, pinned action check, non-blocking zizmor workflow audit |
| `flake-update.yml` | weekly, manual | Open a pull request that updates `flake.lock` |
| `dependency-review.yml` | pull request | Review dependency changes. Non-blocking because the dependency graph API returns 403 for this repository. |
| `prune-issues.yml` | every 3 days, manual | Close stale security finding issues |

`build-scan.yml` does not upload the built system. It reads the SBOM from a temporary file and scans that file. Issue reports run only on push and manual triggers, so pull requests do not create issues.

## Security report issues

CI uses four labels.

- `security-summary`: the single rolling report for Muramasa. CI updates it in place.
- `security-finding`: one issue per vulnerability and package pair. CI reopens or updates issues for findings that persist.
- `security-keep`: add this label to a finding issue to keep it open. Cleanup and auto-close skip labeled issues.
- `security`: applied to all CI security issues.

`prune-issues.yml` closes `security-finding` issues older than 3 days unless they carry `security-keep`. The rolling summary stays open.

## Included tooling

Ghostty, bash with Starship, Neovim, git, lazygit, Mango WM from the `mangowm` input, the Quickshell package from the `quickshell` input, Waybar, wofi, wlogout, mpv, Google Chrome, OBS Studio, Steam, Tailscale, Docker, Lima, Flatpak via the `nix-flatpak` input with the Flathub and FlatPark remotes, and the latest NVIDIA production driver with open kernel modules.

The gaming profile in `modules/attrs/gaming/default.nix` adds a Gamescope session, MangoHud, vkBasalt, Protontricks, SteamCMD, Wine with Winetricks, StreamController, and Steam controller support. It also opens the firewall for Steam remote play and LAN game transfers.

Flatpak remotes and packages are declared in `modules/features/flatpak/default.nix`. FlatPark is a community remote used alongside Flathub. Each app is pinned to an OSTree commit. `renovate.json` defines a custom manager that reads the ref URL beside each pin and opens a pull request when the remote commit changes. `nix-flatpak` does not auto-update pinned commits. Flatpak applications live outside the Nix store, so they are not in the CycloneDX SBOM that Trivy scans.

Quickshell is installed without a shell config. Add a QML config when you have one.

## Agent support

`AGENTS.md` holds repo rules for coding agents. OpenCode project skills live in `.opencode/skills/`: `freyja-nixos-module` for module edits, `freyja-ci` for workflow and issue reporter edits, and `freyja-verify-and-install` for verification and installation.
