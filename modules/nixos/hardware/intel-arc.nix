# Intel Arc B570 (Battlemage) GPU support.
# Uses the latest Linux kernel for up-to-date `xe` DRM driver + Mesa Vulkan/ANV.
{ lib, pkgs, ... }:
{
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

  # Load modern Intel `xe` driver in initrd so Plymouth & Wayland start cleanly
  boot.initrd.kernelModules = [ "xe" ];

  hardware.enableRedistributableFirmware = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Required for 32-bit Steam / Proton games
    extraPackages = with pkgs; [
      intel-media-driver # VA-API hardware video decode/encode
      vpl-gpu-rt # Intel oneVPL / QuickSync runtime
      intel-compute-runtime # OpenCL / Level Zero compute
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  environment.systemPackages = with pkgs; [
    vulkan-tools
    libva-utils
    mesa-demos
  ];
}
