{self, ...}: {
  flake.nixosModules.workstation = {
    imports = with self.nixosModules; [
      developer
      desktopEnvironment
      mpv
      chrome
      obs
      gaming
      tailscale
      docker
      lima
      flatpak
    ];
  };
}
