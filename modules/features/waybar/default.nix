{
  flake.nixosModules.waybar = {
    programs.waybar.enable = true;

    xdg.configFile."waybar/config".text = ''
      {
        "layer": "top",
        "position": "top",
        "modules-left": [ "cpu", "memory" ],
        "modules-right": [ "clock" ],
        "clock": {
          "format": "{:%Y-%m-%d %H:%M}"
        }
      }
    '';
  };
}
