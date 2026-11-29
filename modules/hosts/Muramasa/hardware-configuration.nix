# EXAMPLE hardware configuration for a generic x86_64 UEFI machine.
# Replace fileSystems."/" with the output of:
#   nixos-generate-config --show-hardware-config
# before the first install. This file is a template, not a detected machine.

{
  lib,
  options,
  ...
}:
let
  # import-tree also imports this file as a flake-parts module, where NixOS
  # options such as `boot` do not exist. Only contribute them in NixOS.
  inNixOS = !(options ? flake);
in
{
  config = lib.mkIf inNixOS {
    boot.initrd.availableKernelModules = [
      "ahci"
      "nvme"
      "usb_storage"
      "virtio_blk"
      "virtio_pci"
      "virtio_scsi"
      "xhci_pci"
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # EXAMPLE only: replace this mount with real hardware-config output.
    fileSystems."/" = {
      device = "/dev/disk/by-uuid/REPLACE-ME";
      fsType = "ext4";
    };
  };
}
