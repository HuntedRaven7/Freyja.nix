{ self, ... }:
{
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
  };
}
