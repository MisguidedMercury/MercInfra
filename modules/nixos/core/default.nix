# Core NixOS modules imported by EVERY host in MercInfra (Desktop, Laptop, RPi, Server).
{ ... }:
{
  imports = [
    ./nix.nix
    ./locale.nix
    ./users.nix
    ./networking.nix
    ./btrfs.nix
    ./fonts.nix
    ./cockpit.nix
    ./sops.nix
  ];

  # Keep stateVersion pinned cleanly for a fresh late-2026 NixOS install
  system.stateVersion = "26.11";
}
