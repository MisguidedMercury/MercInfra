# Networking, Firewall, SSH, mDNS, and Tailscale mesh VPN across all hosts.
{ lib, pkgs, ... }:
{
  networking = {
    networkmanager.enable = true;

    # Strict firewall by default; trust the encrypted Tailscale mesh interface so
    # Cockpit, SSH, and self-hosted services work seamlessly between your devices.
    firewall = {
      enable = true;
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ 41641 ]; # Tailscale direct WireGuard port
    };
  };

  # Tailscale mesh VPN enabled on every host at boot.
  # First boot: run `sudo tailscale up` (or wire an authKeyFile via sops-nix).
  services.tailscale = {
    enable = true;
    openFirewall = true;
    useRoutingFeatures = lib.mkDefault "client";
  };

  # OpenSSH enabled on every host (safe defaults; accessible over Tailscale & LAN)
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      # Keep password auth enabled during initial bootstrap with "chloe",
      # then flip to `false` once you add your SSH public keys to `users.nix`.
      PasswordAuthentication = lib.mkDefault true;
      KbdInteractiveAuthentication = false;
      X11Forwarding = false;
    };
  };

  # Local network discovery (.local hostnames)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    publish = {
      enable = true;
      addresses = true;
      workstation = true;
    };
  };

  # Ensure Tailscale CLI and network tools are always handy
  environment.systemPackages = with pkgs; [
    tailscale
    ethtool
    nmap
  ];
}
