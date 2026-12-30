# COSMIC Desktop Environment + COSMIC Greeter (Desktop & Laptop hosts).
# Shared across both workstations for a single fluid desktop experience, while
# remaining cleanly isolated in its own module for future customization.
{ ... }:
{
  imports = [ ./common.nix ];

  services.desktopManager.cosmic = {
    enable = true;
    xwayland.enable = true;
  };

  services.displayManager.cosmic-greeter.enable = true;

  # Performance-friendly Wayland portal defaults for COSMIC
  services.system76-scheduler.enable = true;
}
