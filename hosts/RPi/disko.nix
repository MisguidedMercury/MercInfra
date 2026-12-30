# Disko declarative partitioning for Raspberry Pi 5:
# GPT -> 1G FAT32 Firmware/Boot (`/boot/firmware`) + LUKS2 (unattended local keyfile) -> Btrfs subvolumes.
#
# Works with microSD (`/dev/mmcblk0`), USB SSD (`/dev/sda`), or NVMe HAT (`/dev/nvme0n1`).
# `scripts/install.sh` lets you pick your target block device interactively.
{ lib, ... }:
{
  disko.devices = {
    disk.main = {
      type = "disk";
      device = lib.mkDefault "/dev/mmcblk0";
      content = {
        type = "gpt";
        partitions = {
          firmware = {
            size = "1G";
            type = "0700"; # Microsoft basic data / FAT32 for RPi EEPROM firmware
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot/firmware";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks = {
            size = "100%";
            content = {
              type = "luks";
              name = "crypted";
              passwordFile = "/tmp/disko.key"; # Recovery passphrase (slot 0)
              additionalKeyFiles = [ "/tmp/rpi-luks.key" ]; # Unattended keyfile (slot 1)
              settings = {
                allowDiscards = true;
                # Unlocked automatically in initrd via `boot.initrd.secrets."/etc/luks.key"`
                keyFile = "/etc/luks.key";
              };
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "/@" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                  "/@home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                  "/@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                  "/@srv" = {
                    mountpoint = "/srv";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                  "/@persist" = {
                    mountpoint = "/persist";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                  "/@log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "compress=zstd:1"
                      "noatime"
                    ];
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
