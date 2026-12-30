# Raspberry Pi 5 (8GB) hardware & kernelboot glue using nvmd/nixos-raspberrypi.
{
  config,
  lib,
  pkgs,
  nixos-raspberrypi,
  ...
}:
{
  imports = with nixos-raspberrypi.nixosModules; [
    raspberry-pi-5.base
    raspberry-pi-5.bluetooth
  ];

  boot = {
    # Multi-generation Raspberry Pi kernelboot (manages /boot/firmware declaratively)
    loader.raspberry-pi.bootloader = "kernel";

    # Plymouth NixOS logo splash on HDMI output if a screen is attached
    plymouth = {
      enable = true;
      theme = "nixos-bgrt";
      themePackages = [ pkgs.nixos-bgrt-plymouth ];
    };

    initrd.systemd.enable = true;
    initrd.verbose = false;
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
    ];
  };

  hardware.enableRedistributableFirmware = true;

  # Tag NixOS generations cleanly with RPi variant & kernel version
  system.nixos.tags =
    let
      cfg = config.boot.loader.raspberry-pi;
    in
    [
      "raspberry-pi-${cfg.variant}"
      cfg.bootloader
      config.boot.kernelPackages.kernel.version
    ];
}
