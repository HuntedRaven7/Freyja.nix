{
  flake.nixosModules.gamescope = {
    programs.gamescope.enable = true;
    programs.gamescope.capSysNice = true;
  };
}
