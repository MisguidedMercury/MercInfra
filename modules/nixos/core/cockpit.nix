# Cockpit web management console on EVERY host (port 9090).
# Accessible over Tailscale (tailscale0 is trusted in networking.nix) so you can
# manage Desktop, Laptop, RPi, and Server right from your phone or browser.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.cockpit = {
    enable = true;
    port = 9090;
    # Kept closed on public WAN/LAN by default; reachable via Tailscale mesh.
    # Set to `true` on a specific host if you also want direct LAN access.
    openFirewall = lib.mkDefault false;

    plugins =
      with pkgs;
      [
        cockpit-files
        cockpit-podman
      ]
      ++ lib.optionals config.virtualisation.libvirtd.enable [
        cockpit-machines
      ];

    settings = {
      WebService = {
        # Allow Tailscale MagicDNS / reverse-proxy access smoothly from mobile
        AllowUnencrypted = true;
      };
    };
  };

  # Enable Podman socket so Cockpit Podman works out of the box if desired
  virtualisation.podman = {
    enable = lib.mkDefault true;
    dockerSocket.enable = lib.mkDefault false;
  };
}
