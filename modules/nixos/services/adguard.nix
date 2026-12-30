# Portable AdGuard Home DNS & Ad-Blocking module.
# Toggle with `merc.services.adguard.enable = true;` on RPi (or Server).
# Keeps settings mutable on disk so you can add blocklists & rewrites from the
# web UI while Nix manages the package, service unit, and firewall ports.
{ config, lib, ... }:
let
  cfg = config.merc.services.adguard;
in
{
  options.merc.services.adguard = {
    enable = lib.mkEnableOption "AdGuard Home network-wide DNS & ad blocker";

    webPort = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "Port for the AdGuard Home web admin UI.";
    };

    openDnsFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Open TCP/UDP port 53 on LAN/Tailscale for DNS resolution.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.adguardhome = {
      enable = true;
      openFirewall = false; # Web UI stays behind Tailscale / Caddy; DNS opened below
      mutableSettings = true;
      settings = {
        http = {
          address = "0.0.0.0:${toString cfg.webPort}";
        };
        dns = {
          bind_hosts = [ "0.0.0.0" ];
          port = 53;
          upstream_dns = [
            "https://dns.quad9.net/dns-query"
            "https://cloudflare-dns.com/dns-query"
          ];
          bootstrap_dns = [
            "9.9.9.9"
            "1.1.1.1"
          ];
          enable_dnssec = true;
          ratelimit = 0;
        };
        filtering = {
          protection_enabled = true;
          filtering_enabled = true;
        };
        filters = [
          {
            enabled = true;
            url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
            name = "AdGuard DNS filter";
            id = 1;
          }
          {
            enabled = true;
            url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt";
            name = "AdAway Default Blocklist";
            id = 2;
          }
        ];
      };
    };

    # Free port 53 from systemd-resolved stub listener if enabled
    services.resolved.extraConfig = ''
      DNSStubListener=no
    '';

    networking.firewall = lib.mkIf cfg.openDnsFirewall {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };
  };
}
