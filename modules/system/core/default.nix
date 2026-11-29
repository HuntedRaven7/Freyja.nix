{
  flake.nixosModules.core = {pkgs, ...}: {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Track the latest mainline kernel available in nixpkgs.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    i18n.defaultLocale = "en_US.UTF-8";
    time.timeZone = "America/Toronto";

    nix.settings.experimental-features = ["nix-command" "flakes"];
    nix.settings.trusted-users = ["root" "quinn"];

    nixpkgs.config.allowUnfree = true;

    networking.networkmanager.enable = true;

    system.stateVersion = "26.11";

    environment.systemPackages = with pkgs; [
      curl
      wget
      unzip
      usbutils
      lsof
      vim
      distrobox
    ];

    services.openssh.enable = true;
  };
}
