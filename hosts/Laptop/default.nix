# Laptop — Daily Driver, Development & Light Gaming
# Hardware: Intel Core i5-11500H + NVIDIA RTX 3050 Ti (PRIME offload)
# Desktop:  Umbriel + Noctalia Shell + Noctalia Greeter + Luciole file manager
# Dev:      Rust, Blood, Dart/Flutter, Python + Zed (all LSPs) + Helix
# Boot:     Limine (Solitude theme) + Plymouth (NixOS BGRT) + Btrfs/LUKS (passphrase at boot)
{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/nixos/core/boot-limine.nix
    ../../modules/nixos/hardware/intel-cpu.nix
    ../../modules/nixos/hardware/nvidia-prime.nix
    ../../modules/nixos/desktop/umbriel-noctalia.nix
    ../../modules/nixos/gaming
    ../../modules/nixos/dev/virtualization.nix
    ../../modules/nixos/services/merc-control-plane.nix
  ];

  # Override these if `lspci | grep -iE 'vga|3d'` reports different PCI bus IDs on your laptop:
  merc.hardware.nvidiaPrime = {
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };

  # Clean laptop lid & power button defaults
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "lock";
    HandlePowerKey = "suspend";
  };

  # Enable touchpad natural scrolling & tap-to-click cleanly
  services.libinput = {
    enable = true;
    touchpad = {
      naturalScrolling = true;
      tapping = true;
      disableWhileTyping = true;
    };
  };
}
