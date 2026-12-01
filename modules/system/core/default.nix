{
  flake.nixosModules.core = {
    inputs,
    pkgs,
    ...
  }: {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # CachyOS kernel (CachyOS patches + tuning, default `latest` variant).
    # The NVIDIA driver follows boot.kernelPackages, so it picks up the matching
    # NVIDIA module for this kernel automatically.
    nixpkgs.overlays = [inputs.cachyos-kernel.overlays.pinned];
    boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

    i18n.defaultLocale = "en_US.UTF-8";
    time.timeZone = "America/Toronto";

    nix.settings.experimental-features = ["nix-command" "flakes"];
    nix.settings.trusted-users = ["root" "quinn"];
    # CachyOS kernel binary cache, so the kernel and its modules come from
    # cache.lantian.pub instead of being built locally.
    nix.settings.substituters = [
      "https://cache.nixos.org/"
      "https://cache.lantian.pub/lantian"
    ];
    nix.settings.trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];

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
