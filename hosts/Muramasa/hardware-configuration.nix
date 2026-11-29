# EXAMPLE hardware configuration for a generic x86_64 UEFI machine.
# Replace this file with the output of:
#   nixos-generate-config --show-hardware-config
# before the first install. This file is a template, not a detected machine.

{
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

  # EXAMPLE only. Replace this mount with real hardware-config output.
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/REPLACE-ME";
    fsType = "ext4";
  };
}
