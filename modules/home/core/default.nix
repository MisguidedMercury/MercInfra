# Core Home Manager profile for `mercury` across all MercInfra hosts.
# Automatically adapts GUI apps/wallpapers for Desktop & Laptop while keeping
# RPi and Server lean and fast over SSH.
{
  lib,
  hostName,
  ...
}:
let
  isGui = builtins.elem hostName [
    "Desktop"
    "Laptop"
  ];
in
{
  imports = [
    ./zsh.nix
    ./git.nix
    ./fastfetch.nix
    ../dev/helix.nix
  ]
  ++ lib.optionals isGui [
    ./kitty.nix
    ./apps.nix
  ];

  home = {
    username = "mercury";
    homeDirectory = "/home/mercury";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;

  # Expose the repo's `wallpapers/` folder directly at ~/Pictures/Wallpapers on GUI hosts
  home.file."Pictures/Wallpapers" = lib.mkIf isGui {
    source = ../../../wallpapers;
    recursive = true;
  };

  # Clean XDG user directories & sensible default apps
  xdg = {
    enable = true;
    userDirs = lib.mkIf isGui {
      enable = true;
      createDirectories = true;
    };
    mimeApps = lib.mkIf isGui {
      enable = true;
      defaultApplications = {
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/about" = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
      };
    };
  };
}
