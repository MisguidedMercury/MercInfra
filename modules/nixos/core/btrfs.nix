# Btrfs maintenance, SSD TRIM, zram swap, and OOM protection across all hosts.
{ pkgs, ... }:
{
  # Monthly Btrfs integrity scrub on root filesystem
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  # Weekly SSD TRIM (safe no-op on non-TRIM media)
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # Fast compressed in-RAM swap (great for 8GB RPi & heavy Rust/Flutter/Blood builds)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  # Prevent total system freezes under heavy memory pressure
  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
    enableUserSlices = true;
  };

  environment.systemPackages = with pkgs; [
    btrfs-progs
    compsize
  ];
}
