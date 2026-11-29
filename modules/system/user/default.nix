{
  flake.nixosModules.user = { pkgs, ... }: {
    programs.zsh.enable = true;

    users.defaultUserShell = pkgs.zsh;

    users.users.quinn = {
      isNormalUser = true;
      description = "Quinn";
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "docker"
        "networkmanager"
        "video"
        "audio"
      ];
    };
  };
}
