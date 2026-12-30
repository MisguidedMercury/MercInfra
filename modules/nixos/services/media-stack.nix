# Portable Self-Hosted Media & Acquisition Stack.
#
# Toggle with `merc.services.mediaStack.enable = true;` on ANY host.
# Starts on `RPi` while offsite; when your dedicated `Server` is built, simply
# set `merc.services.mediaStack.enable = false;` on `RPi` and `true` on `Server`
# (and rsync `/srv/media` + `/var/lib/{jellyfin,audiobookshelf,navidrome,kavita,...}`).
#
# Unified TRaSH-Guides directory layout under `/srv/media` enables instant atomic
# moves & hardlinks on Btrfs with zero duplicate disk usage.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.merc.services.mediaStack;
  mediaDir = cfg.mediaDir;
  kavitaTokenPath = "/var/lib/kavita/token.key";
in
{
  options.merc.services.mediaStack = {
    enable = lib.mkEnableOption "MercInfra portable self-hosted media & *arr stack";

    mediaDir = lib.mkOption {
      type = lib.types.str;
      default = "/srv/media";
      description = "Root directory for movies, TV, anime, music, audiobooks, books, and downloads.";
    };

    enableArrStack = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Sonarr, Radarr, Lidarr, Prowlarr, Bazarr, Seerr, and qBittorrent.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Shared `media` group so Jellyfin, Navidrome, Audiobookshelf, Kavita, *arr,
    # qBittorrent, and `mercury` can seamlessly read/write `/srv/media`.
    users.groups.media = { };
    users.users.mercury.extraGroups = [ "media" ];

    # Create unified TRaSH-Guides media directory structure automatically
    systemd.tmpfiles.rules = [
      "d ${mediaDir}            0775 root media -"
      "d ${mediaDir}/movies     0775 root media -"
      "d ${mediaDir}/tv         0775 root media -"
      "d ${mediaDir}/anime      0775 root media -"
      "d ${mediaDir}/music      0775 root media -"
      "d ${mediaDir}/audiobooks 0775 root media -"
      "d ${mediaDir}/podcasts   0775 root media -"
      "d ${mediaDir}/books      0775 root media -"
      "d ${mediaDir}/comics     0775 root media -"
      "d ${mediaDir}/downloads  0775 root media -"
      "d ${mediaDir}/downloads/complete   0775 root media -"
      "d ${mediaDir}/downloads/incomplete 0775 root media -"
    ];

    # ── Movies, TV Shows, & Anime: Jellyfin (port 8096) ──────────────────────
    services.jellyfin = {
      enable = true;
      group = "media";
      openFirewall = false; # Exposed over Tailscale (tailscale0 trusted) & Caddy
    };

    # ── Audiobooks & Podcasts: Audiobookshelf (port 8000) ────────────────────
    services.audiobookshelf = {
      enable = true;
      host = "0.0.0.0";
      port = 8000;
      group = "media";
      openFirewall = false;
    };

    # ── Music Streaming: Navidrome (port 4533) ───────────────────────────────
    services.navidrome = {
      enable = true;
      group = "media";
      openFirewall = false;
      settings = {
        Address = "0.0.0.0";
        Port = 4533;
        MusicFolder = "${mediaDir}/music";
        EnableSharing = true;
        EnableTranscodingConfig = true;
      };
    };

    # ── Books, Comics, & Manga: Kavita (port 5000) ───────────────────────────
    # Auto-generates a 512-bit TokenKey on first boot if not already present,
    # keeping this public repo secret-free while satisfying Kavita's security check.
    systemd.services.kavita-init-token = {
      description = "Ensure Kavita 512-bit TokenKey exists";
      wantedBy = [ "kavita.service" ];
      before = [ "kavita.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        mkdir -p /var/lib/kavita
        if [ ! -s "${kavitaTokenPath}" ]; then
          ${pkgs.coreutils}/bin/head -c 64 /dev/urandom | ${pkgs.coreutils}/bin/base64 -w0 > "${kavitaTokenPath}"
          chmod 0600 "${kavitaTokenPath}"
          chown kavita:kavita "${kavitaTokenPath}" || true
        fi
      '';
    };

    services.kavita = {
      enable = true;
      settings = {
        Port = 5000;
        IpAddresses = "0.0.0.0,::";
        TokenKey = "@token_key@";
      };
      credentials.token_key = kavitaTokenPath;
    };
    users.users.kavita.extraGroups = [ "media" ];

    # ── *arr Acquisition Suite & Download Client ─────────────────────────────
    services.sonarr = lib.mkIf cfg.enableArrStack {
      enable = true;
      group = "media";
      openFirewall = false; # Port 8989
    };

    services.radarr = lib.mkIf cfg.enableArrStack {
      enable = true;
      group = "media";
      openFirewall = false; # Port 7878
    };

    services.lidarr = lib.mkIf cfg.enableArrStack {
      enable = true;
      group = "media";
      openFirewall = false; # Port 8686
    };

    services.prowlarr = lib.mkIf cfg.enableArrStack {
      enable = true;
      openFirewall = false; # Port 9696
    };

    services.bazarr = lib.mkIf cfg.enableArrStack {
      enable = true;
      group = "media";
      openFirewall = false; # Port 6767
    };

    # Seerr (unified requests manager for Jellyfin, formerly Jellyseerr)
    services.seerr = lib.mkIf cfg.enableArrStack {
      enable = true;
      port = 5055;
      openFirewall = false;
    };

    services.qbittorrent = lib.mkIf cfg.enableArrStack {
      enable = true;
      group = "media";
      webuiPort = 8080;
      openFirewall = false;
      serverConfig = {
        Preferences = {
          Downloads.SavePath = "${mediaDir}/downloads/complete";
          Downloads.TempPath = "${mediaDir}/downloads/incomplete";
          Downloads.TempPathEnabled = true;
        };
      };
    };
  };
}
