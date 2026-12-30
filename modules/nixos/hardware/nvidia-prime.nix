# NVIDIA RTX 3050 Ti + Intel iGPU hybrid PRIME offload (Laptop).
# Intel iGPU drives the desktop by default for long battery life; use
# `nvidia-offload <cmd>` (or Steam launch option `nvidia-offload %command%`)
# to run games on the RTX 3050 Ti.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.merc.hardware.nvidiaPrime;
in
{
  options.merc.hardware.nvidiaPrime = {
    intelBusId = lib.mkOption {
      type = lib.types.str;
      default = "PCI:0:2:0";
      description = "PCI Bus ID of the integrated Intel GPU (check with `lspci | grep -i vga`).";
    };
    nvidiaBusId = lib.mkOption {
      type = lib.types.str;
      default = "PCI:1:0:0";
      description = "PCI Bus ID of the discrete NVIDIA RTX 3050 Ti (check with `lspci | grep -i nvidia`).";
    };
  };

  config = {
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vpl-gpu-rt
      ];
    };

    hardware.nvidia = {
      modesetting.enable = true;
      # Ampere (RTX 3050 Ti) supports the open kernel module cleanly
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      # Fine-grained D3 power management lets the 3050 Ti sleep when idle
      powerManagement = {
        enable = true;
        finegrained = true;
      };

      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true; # Provides `nvidia-offload` wrapper on PATH
        };
        intelBusId = cfg.intelBusId;
        nvidiaBusId = cfg.nvidiaBusId;
      };
    };

    environment.systemPackages = with pkgs; [
      vulkan-tools
      nvtopPackages.full
    ];
  };
}
