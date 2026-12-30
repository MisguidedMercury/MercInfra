# AMD Ryzen CPU support (Desktop: Ryzen 5 5600X).
{ config, pkgs, ... }:
{
  hardware.cpu.amd.updateMicrocode = config.hardware.enableRedistributableFirmware;
  boot.kernelModules = [ "kvm-amd" ];
  environment.systemPackages = [ pkgs.lm_sensors ];
}
