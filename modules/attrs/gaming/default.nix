{self, ...}: {
  flake.nixosModules.gaming = {
    imports = with self.nixosModules; [
      steam
      gamescope
      gamingTools
      streamController
    ];

    hardware.steam-hardware.enable = true;
  };
}
