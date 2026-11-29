{
  flake.nixosModules.wlogout = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.wlogout ];

    xdg.configFile."wlogout/layout".text = ''
      [
        { "label": "lock", "action": "loginctl lock-session", "keybind": "l" },
        { "label": "logout", "action": "loginctl terminate-user $USER", "keybind": "e" },
        { "label": "shutdown", "action": "systemctl poweroff", "keybind": "s" }
      ]
    '';
  };
}
