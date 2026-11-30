# GitOps deployment

Muramasa runs the configuration from this repository. Git `main` is the source of truth. CI checks every pull request before it merges. The machine pulls the remote flake at boot and at 03:00, so a merge reaches the system on the next run of those units.

## Pinned revisions

`flake.lock` pins every input to a commit SHA. The NixOS configuration writes two files on the machine.

- `/etc/freyja/revision` holds the commit SHA of this repository that the system was built from.
- `/etc/freyja/inputs.json` maps each input name to its locked commit SHA.

Read those files to see what the running system uses. A build from a dirty local tree has no `self.rev`, so the revision file says `unknown`. A rebuild from the remote flake always has a SHA.

## Update units

`freyja-update.service` runs at boot. `freyja-update.timer` runs at 03:00 with a 30 minute random delay. Both run `nixos-rebuild switch --flake github:HuntedRaven7/Freyja.nix#Muramasa`. Neither unit reboots the machine.

## Gate

Protect `main` so only pull requests that pass CI can merge. A direct push to `main` reaches the machine on the next update run before CI finishes.

## Promotion

The machine tracks the tip of `main`. It does not track a promoted SHA. Promoting a SHA would need a pointer file written by CI after green checks and a fetch of that pointer before the build. That changes the update command and is not configured here.
