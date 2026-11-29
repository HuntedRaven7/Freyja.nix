{self, ...}: {
  flake.nixosModules.workstation = {
    imports = with self.nixosModules; [
      developer
      desktopEnvironment
      mpv
      chromium
      obs
      steam
      tailscale
      docker
      lima
      flatpak
    ];
  };
}
