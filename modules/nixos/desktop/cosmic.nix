# COSMIC Desktop Environment + COSMIC Greeter (Desktop host).
# Kept cleanly isolated in its own module so swapping to a custom compositor
# (e.g. a future DenialWM-inspired ecosystem) is a single-line import change.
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
