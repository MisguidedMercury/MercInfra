# Gaming stack: Steam + ProtonPlus (CachyOS Proton) + GameMode + Gamescope + MangoHud.
# Imported by both Desktop (primary gaming) and Laptop (light gaming via PRIME offload).
{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
    localNetworkGameTransfers.openFirewall = true;
    gamescopeSession.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin # Handy fallback alongside CachyOS Proton managed via ProtonPlus
    ];
  };

  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
      };
      custom = {
        start = "${pkgs.libnotify}/bin/notify-send 'GameMode' 'Optimizations activated'";
        end = "${pkgs.libnotify}/bin/notify-send 'GameMode' 'Optimizations deactivated'";
      };
    };
  };

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  # Controller support (Xbox, PlayStation DualSense, Switch Pro, Steam Controller)
  hardware.steam-hardware.enable = true;

  # Increase mmap limit for modern Windows games under Proton/Wine (e.g. Star Citizen, Hogwarts, etc.)
  boot.kernel.sysctl = {
    "vm.max_map_count" = 2147483642;
  };

  environment.systemPackages = with pkgs; [
    protonplus # Manage CachyOS Proton & GE-Proton builds declaratively/graphically
    mangohud
    goverlay
    protontricks
  ];
}
