{self, ...}: {
  flake.nixosModules.desktopEnvironment = {
    imports = with self.nixosModules; [
      ghostty
      mango
      quickshell
      waybar
      wofi
      wlogout
    ];

    programs.mango.enable = true;

    # Text-based login; ly picks up the Mango Wayland session registered by
    # programs.mango.addLoginEntry.
    services.displayManager.ly.enable = true;
  };
}
