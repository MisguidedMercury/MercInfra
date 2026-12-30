# Server — Future Dedicated Home Server / Mini PC (x86_64-linux)
# Role:   Takes over the full Self-Hosted Media Stack + KVM Virtualization +
#         Cockpit (with Machines/Podman/Files) + Tailscale + Limine/Plymouth.
# Boot:   Btrfs + LUKS2 + TPM2 auto-unlock (zero-touch reboots with recovery passphrase).
#
# When your Mini PC / Home Server arrives:
#   1. Run the Live ISO installer and select `Server`.
#   2. Copy `/srv/media` and `/var/lib/{jellyfin,audiobookshelf,navidrome,kavita,...}`
#      from `RPi` -> `Server`.
#   3. Set `merc.services.mediaStack.enable = false;` in `hosts/RPi/default.nix`.
{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/nixos/core/boot-limine.nix
    ../../modules/nixos/dev/virtualization.nix
    ../../modules/nixos/services/media-stack.nix
    ../../modules/nixos/services/adguard.nix
    ../../modules/nixos/services/reverse-proxy.nix
    ../../modules/nixos/services/merc-control-plane.nix
  ];

  # ── Portable Service Toggles ───────────────────────────────────────────────
  merc.services = {
    mediaStack = {
      enable = true;
      enableArrStack = true;
    };
    # AdGuard Home stays on RPi by default; flip to `true` for redundant secondary DNS
    adguard.enable = false;
    reverseProxy.enable = true;
    controlPlane.enableTelemetry = true;
  };

  # Allow Server to act as Tailscale subnet router / exit node
  services.tailscale.useRoutingFeatures = "both";

  # TPM2 hardware security module for unattended encrypted reboots
  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };
  boot.initrd.systemd.tpm2.enable = true;

  # Hardware acceleration for Jellyfin transcoding (Intel QuickSync / AMD VA-API)
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;

  # Always-on headless server — disable sleep
  systemd.targets.sleep.enable = lib.mkDefault false;
  systemd.targets.suspend.enable = lib.mkDefault false;
  systemd.targets.hibernate.enable = lib.mkDefault false;
  systemd.targets.hybrid-sleep.enable = lib.mkDefault false;
}
