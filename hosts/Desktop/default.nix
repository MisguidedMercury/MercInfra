# Desktop — Gaming & Browsing Workstation
# Hardware: AMD Ryzen 5 5600X + Intel Arc B570 (Battlemage)
# Desktop:  COSMIC Desktop + COSMIC Greeter
# Boot:     Limine (Solitude theme) + Plymouth (NixOS BGRT) + Btrfs/LUKS + TPM2 auto-unlock
{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/nixos/core/boot-limine.nix
    ../../modules/nixos/hardware/amd-cpu.nix
    ../../modules/nixos/hardware/intel-arc.nix
    ../../modules/nixos/desktop/cosmic.nix
    ../../modules/nixos/gaming
    ../../modules/nixos/services/merc-control-plane.nix
  ];

  # TPM2 hardware security module support for passwordless LUKS unlock at boot.
  # After first boot, enroll TPM2 once with:
  #   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+7 /dev/disk/by-partlabel/disk-main-luks
  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  boot.initrd.systemd.tpm2.enable = true;

  # Desktop is plugged into AC power; disable aggressive autosleep
  systemd.targets.sleep.enable = lib.mkDefault false;
  systemd.targets.suspend.enable = lib.mkDefault false;
  systemd.targets.hibernate.enable = lib.mkDefault false;
  systemd.targets.hybrid-sleep.enable = lib.mkDefault false;
}
