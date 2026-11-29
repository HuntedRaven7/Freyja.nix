---
name: Freyja verify and install
description: Verify a Freyja.nix change or install the Muramasa NixOS host.
---

Read `AGENTS.md` and `README.md` before starting.

## Verify a change

1. Run `nix run nixpkgs#alejandra -- --check .` when nix is available.
2. Run `nix flake check` when nix is available.
3. Run `/tmp/opencode/node/bin/node --check scripts/*.mjs` if that binary exists, otherwise use the system `node --check`. Run `node scripts/check-pinned-actions.mjs`.
4. Push the branch and run `gh pr checks <number>`. Read failures with `gh run view <id> --log-failed`. CI is the real gate.
5. Never claim a local build passed unless you ran `nix build` yourself.

## Install Muramasa

1. Boot the NixOS installer and mount the target filesystems.
2. Run `nixos-generate-config --show-hardware-config` and replace `hosts/Muramasa/hardware-configuration.nix` with that output. The committed file is an example and does not describe real disks.
3. Commit and push the real hardware config to `main`. The boot unit and timer build from the remote flake, so a local-only edit is replaced on first boot.
4. Run `nixos-install --flake github:HuntedRaven7/Freyja.nix#Muramasa`.
5. Run `nixos-enter`, then set the account password with `passwd quinn`. The repo has no password.

## Updates on the machine

A boot unit and a 03:00 timer run `nixos-rebuild switch --flake github:HuntedRaven7/Freyja.nix#Muramasa`. They use the committed `flake.lock`. Neither unit reboots the machine. A weekly workflow opens a pull request to update the lock. Only merge that pull request after its CI passes.
