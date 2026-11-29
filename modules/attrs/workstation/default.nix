{self, ...}: {
  flake.nixosModules.workstation = {
    imports = with self.nixosModules; [
      developer
      desktopEnvironment
      mpv
      chromium
      obs
      steam
      gaming
      tailscale
      docker
      lima
      flatpak
    ];
  };
}
