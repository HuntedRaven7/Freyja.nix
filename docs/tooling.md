# Installed tooling

This page lists what the workstation installs and where each setting lives. The host composes these modules in `modules/hosts/Muramasa/default.nix` through the workstation bundle in `modules/attrs/workstation/default.nix`.

## Desktop and applications

- Ghostty and bash with Starship.
- Mango WM from the `mangowm` input and the Quickshell package from the `quickshell` input.
- Waybar, wofi, and wlogout.
- mpv, Google Chrome, and OBS Studio.
- Neovim, git, and lazygit.
- Tailscale, Docker, Podman, and Lima.
- Flatpak through the `nix-flatpak` input with the Flathub and FlatPark remotes.
- The latest NVIDIA production driver with open kernel modules.

## Gaming

The gaming profile in `modules/attrs/gaming/default.nix` adds a Gamescope session, MangoHud, vkBasalt, Protontricks, SteamCMD, Wine with Winetricks, StreamController, and Steam controller support. It also opens the firewall for Steam remote play and LAN game transfers.

The Aniyima launchers (anime-game-launcher, honkers-railway-launcher, sleepy-launcher) are enabled there with the ezKEa Cachix binary cache configured.

## Flatpak

Flatpak remotes and packages are declared in `modules/features/flatpak/default.nix`. FlatPark is a community remote used alongside Flathub. Each app is pinned to an OSTree commit. `renovate.json` defines a custom manager that reads the ref URL beside each pin and opens a pull request when the remote commit changes. `nix-flatpak` does not auto-update pinned commits. Flatpak applications live outside the Nix store, so they are not in the CycloneDX SBOM that Trivy scans.

## Quickshell

Quickshell is installed without a shell config. Add a QML config when you have one.
