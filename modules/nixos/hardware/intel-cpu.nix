# Intel mobile CPU support (Laptop: Core i5-11500H).
{ config, pkgs, ... }:
{
  hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;
  boot.kernelModules = [ "kvm-intel" ];

  # Active thermal & power management for Intel laptops
  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;

  environment.systemPackages = with pkgs; [
    lm_sensors
    powertop
  ];
}
