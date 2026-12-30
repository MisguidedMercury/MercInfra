# RPi — Raspberry Pi 5 (8GB) Offsite Host -> Future DNS & Control Plane Node
# Hardware: Raspberry Pi 5 8GB (aarch64-linux via nvmd/nixos-raspberrypi)
# Role Now: Portable Media Stack + AdGuard Home + Caddy Portal + Cockpit + Tailscale
# Role Later: Once `Server` is built, flip `merc.services.mediaStack.enable = false;`
#             here — RPi stays as your always-on AdGuard DNS + MercInfra Flutter
#             control plane host!
# Storage:  Btrfs + LUKS2 with unattended local keyfile (`/boot/firmware/luks.key`)
#           for zero-touch offsite reboots (with passphrase recovery fallback).
{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/nixos/hardware/rpi5.nix
    ../../modules/nixos/services/media-stack.nix
    ../../modules/nixos/services/adguard.nix
    ../../modules/nixos/services/reverse-proxy.nix
    ../../modules/nixos/services/merc-control-plane.nix
  ];

  # ── Portable Service Toggles ───────────────────────────────────────────────
  # Flip `mediaStack.enable` to `false` once `Server` takes over media hosting!
  merc.services = {
    mediaStack = {
      enable = true;
      enableArrStack = true;
    };
    adguard.enable = true;
    reverseProxy.enable = true;
    controlPlane.enableTelemetry = true;
  };

  # Allow RPi to act as a Tailscale subnet router / exit node when offsite
  services.tailscale.useRoutingFeatures = "both";

  # Embed the local LUKS keyfile from /boot/firmware/luks.key into initrd on
  # rebuild so the Pi reboots cleanly unattended while offsite (no TPM2 on RPi 5).
  # `scripts/install.sh` generates `/mnt/boot/firmware/luks.key` and enrolls it in
  # LUKS slot 1 while keeping your recovery passphrase in slot 0.
  boot.initrd.secrets."/etc/luks.key" = "/boot/firmware/luks.key";

  # Headless server — never auto-suspend
  systemd.targets.sleep.enable = lib.mkDefault false;
  systemd.targets.suspend.enable = lib.mkDefault false;
  systemd.targets.hibernate.enable = lib.mkDefault false;
  systemd.targets.hybrid-sleep.enable = lib.mkDefault false;
}
