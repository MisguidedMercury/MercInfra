# Nix daemon settings, flakes, binary caches, automatic garbage collection,
# `nh` helper, and sensible system-wide CLI baseline utilities.
{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      warn-dirty = false;
      trusted-users = [
        "root"
        "@wheel"
      ];
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://nixos-raspberrypi.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
      ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Clean NixOS rebuild & cleanup UX (`nh os switch`, `nh clean all`)
  programs.nh = {
    enable = true;
    flake = "/home/mercury/MercInfra";
  };

  # Allow unpatched dynamically linked binaries (e.g. VS Code/Zed extensions, Flutter tools)
  programs.nix-ld.enable = true;

  # Sensible baseline packages available on every single host (including headless RPi/Server)
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    jq
    yq-go
    ripgrep
    fd
    fzf
    eza
    bat
    btop
    htop
    tree
    tmux
    unzip
    p7zip
    pciutils
    usbutils
    lsof
    dnsutils
    rsync
    age
    sops
    ssh-to-age
    fastfetch
    helix
    nixfmt
    nixfmt-tree
  ];
}
