# Future MercInfra Flutter Control Plane & Telemetry Readiness Hook.
#
# Exposes lightweight Prometheus node metrics on port 9100 (over Tailscale only)
# across every host that imports this module, so the upcoming Flutter web app
# hosted on the Pi can immediately query CPU, RAM, Btrfs disk, temperature,
# systemd unit status, and libvirt VMs without re-architecting the fleet.
{ config, lib, ... }:
let
  cfg = config.merc.services.controlPlane;
in
{
  options.merc.services.controlPlane = {
    enableTelemetry = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Prometheus node_exporter over Tailscale for fleet metrics.";
    };

    metricsPort = lib.mkOption {
      type = lib.types.port;
      default = 9100;
      description = "Port for Prometheus node_exporter metrics.";
    };

    # Reserved toggle for when the MercInfra Flutter web dashboard is ready to deploy on RPi
    enableDashboard = lib.mkEnableOption "MercInfra Flutter web control-plane backend (future)";
  };

  config = lib.mkIf cfg.enableTelemetry {
    services.prometheus.exporters.node = {
      enable = true;
      port = cfg.metricsPort;
      # Keep closed on public interfaces — reachable securely over tailscale0
      openFirewall = false;
      enabledCollectors = [
        "systemd"
        "processes"
        "hwmon"
        "btrfs"
      ];
    };
  };
}
