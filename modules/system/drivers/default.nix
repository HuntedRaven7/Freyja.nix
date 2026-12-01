{
  flake.nixosModules.drivers = {config, ...}: {
    hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.latest;
    hardware.nvidia.open = true;
    hardware.nvidia.modesetting.enable = true;
    # hardware.nvidia only activates when "nvidia" is in the X server video
    # driver list; without this the driver stays disabled and nvidia-smi is
    # never available.
    services.xserver.videoDrivers = ["nvidia"];

    boot.kernelParams = ["nvidia-drm.modeset=1"];
  };
}
