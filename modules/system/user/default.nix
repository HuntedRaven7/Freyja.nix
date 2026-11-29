{
  flake.nixosModules.user = {pkgs, ...}: {
    programs.bash = {
      enable = true;

      # A practical interactive shell without a custom prompt file: Starship
      # owns the prompt, these are just history and navigation conveniences.
      interactiveShellInit = ''
        export HISTSIZE=10000
        export HISTFILESIZE=20000
        export HISTCONTROL=ignoredups:ignorespace
        shopt -s histappend
      '';

      shellAliases = {
        ll = "ls -alh";
        la = "ls -A";
        ".." = "cd ..";
        "..." = "cd ../..";
        gs = "git status";
      };
    };

    # No settings is intentional: Starship uses its stock look, so there is
    # no starship.toml to maintain.
    programs.starship = {
      enable = true;
      enableBashIntegration = true;
    };

    users.defaultUserShell = pkgs.bash;

    users.users.quinn = {
      isNormalUser = true;
      description = "Quinn";
      shell = pkgs.bash;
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
