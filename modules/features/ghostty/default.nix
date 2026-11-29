{
  flake.nixosModules.ghostty = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ghostty ];

    xdg.configFile."ghostty/config".text = ''
      font-size = 12
      theme = dark
    '';
  };
}
