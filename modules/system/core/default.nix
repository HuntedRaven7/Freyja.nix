{
  flake.nixosModules.core = { pkgs, ... }: {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    i18n.defaultLocale = "en_US.UTF-8";
    time.timeZone = "UTC";

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.settings.trusted-users = [ "root" "quinn" ];

    nixpkgs.config.allowUnfree = true;

    system.stateVersion = "25.05";

    environment.systemPackages = with pkgs; [
      curl
      wget
      unzip
      usbutils
      lsof
      vim
    ];

    services.openssh.enable = true;
  };
}
