# Shared desktop foundation for GUI hosts (Desktop & Laptop).
# Audio (PipeWire), Bluetooth, Polkit, removable media, and Wayland env defaults.
{ pkgs, ... }:
{
  # PipeWire audio stack with low-latency ALSA (32-bit for gaming) + PulseAudio + JACK
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Bluetooth enabled & auto-powered on boot
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Battery reporting for Bluetooth headsets/controllers
        FastConnectable = true;
      };
    };
  };

  # Polkit, GVFS, trash/automount support for file managers (COSMIC Files & Luciole)
  security.polkit.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;
  services.power-profiles-daemon.enable = true;

  # Sensible Wayland-native defaults across Electron, Chromium, Firefox, Qt, and SDL
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland";
    TERMINAL = "kitty";
    BROWSER = "firefox";
  };

  # Helpful GUI system utilities available on both Desktop and Laptop
  environment.systemPackages = with pkgs; [
    wl-clipboard
    cliphist
    pavucontrol
    playerctl
    brightnessctl
    libnotify
  ];
}
