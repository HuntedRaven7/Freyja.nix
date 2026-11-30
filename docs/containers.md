# Containers

Docker and Podman are both enabled and active on Muramasa. Docker starts its daemon at boot through `docker.service`. Podman is daemonless and starts `podman.socket` through `sockets.target`.

Each engine keeps its own command. Run `docker` for Docker and `podman` for Podman. No alias connects the two. The Podman module in `modules/features/podman/default.nix` sets `dockerCompat = false` so NixOS does not create a fake `docker` binary. It also sets `dockerSocket.enable = false` so NixOS does not link the Podman socket to `/run/docker.sock`. Both options conflict with Docker when enabled.

Podman Desktop is installed as a Flatpak. This configuration adds no socket override for it, so check that it finds Podman's own socket after the next switch.

GPU access inside containers needs `hardware.nvidia-container-toolkit.enable`. That setting is off. It affects both engines.
