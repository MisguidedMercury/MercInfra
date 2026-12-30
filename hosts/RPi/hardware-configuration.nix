# Placeholder hardware-configuration.nix for Raspberry Pi 5 (aarch64-linux).
# `scripts/install.sh` regenerates this via `nixos-generate-config --no-filesystems`.
{
  lib,
  modulesPath,
  ...
}:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "usbhid"
    "usb_storage"
    "sd_mod"
    "mmc_block"
  ];

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
}
