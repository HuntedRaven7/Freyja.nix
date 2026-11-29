{
  flake.nixosModules.drivers = { config, ... }: {
    hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.latest;
    hardware.nvidia.open = true;
    hardware.nvidia.modesetting.enable = true;

    boot.kernelParams = [ "nvidia-drm.modeset=1" ];
  };
}
