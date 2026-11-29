{
  flake.nixosModules.gamingTools = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      mangohud
      vkbasalt
      protontricks
      steamcmd
      wineWow64Packages.full
      winetricks
    ];
  };
}
