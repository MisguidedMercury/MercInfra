# Customized Solitude-themed Limine UEFI bootloader + Plymouth NixOS BGRT splash.
# Imported by x86_64 hosts (Desktop, Laptop, Server). RPi uses kernelboot via nixos-raspberrypi.
{
  lib,
  pkgs,
  hostName,
  solitude,
  ...
}:
let
  h = solitude.hex;
in
{
  boot = {
    # systemd-based initrd enables TPM2 auto-unlock (Desktop/Server),
    # clean Plymouth LUKS password prompt (Laptop), and fast parallel boot.
    initrd.systemd.enable = true;

    # Quiet boot so Plymouth's NixOS symbol cleanly hides startup logs
    initrd.verbose = false;
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];

    # Plymouth splash screen displaying the spinning NixOS logo
    plymouth = {
      enable = true;
      theme = "nixos-bgrt";
      themePackages = [ pkgs.nixos-bgrt-plymouth ];
    };

    loader = {
      timeout = lib.mkDefault 3;
      efi.canTouchEfiVariables = true;

      limine = {
        enable = true;
        efiSupport = true;
        maxGenerations = 15;
        enableEditor = false; # Prevent `init=/bin/sh` bypass on encrypted hosts

        style = {
          wallpapers = [ solitude.defaultWallpaper ];
          wallpaperStyle = "stretched";
          backdrop = h.bg;

          interface = {
            branding = "MercInfra // ${hostName}";
            brandingColor = h.fgBright;
            helpColor = h.fgMuted;
            helpColorBright = h.ember;
          };

          graphicalTerminal = {
            enable = true;
            font.scale = "1x1";
            font.spacing = 1;
            margin = 36;
            marginGradient = 12;

            # Semi-transparent Solitude background (TT=CC ~80% opacity + RRGGBB)
            background = "cc${h.bg}";
            foreground = h.fg;
            brightBackground = h.bgElevated;
            brightForeground = h.fgBright;

            # 8 standard ANSI colors: black;red;green;brown;blue;magenta;cyan;gray
            palette = lib.concatStringsSep ";" [
              h.color0
              h.color1
              h.color2
              h.color3
              h.color4
              h.color5
              h.color6
              h.color7
            ];

            # 8 bright ANSI colors: darkgray;bred;bgreen;yellow;bblue;bmagenta;bcyan;white
            brightPalette = lib.concatStringsSep ";" [
              h.color8
              h.color9
              h.color10
              h.color11
              h.color12
              h.color13
              h.color14
              h.color15
            ];
          };
        };
      };
    };
  };
}
