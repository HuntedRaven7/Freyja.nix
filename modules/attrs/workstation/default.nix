{self, ...}: {
  flake.nixosModules.workstation = {
    imports = with self.nixosModules; [
      developer
      desktopEnvironment
      mpv
      chromium
      obs
      gaming
      tailscale
      docker
      lima
      flatpak
    ];
  };
}
