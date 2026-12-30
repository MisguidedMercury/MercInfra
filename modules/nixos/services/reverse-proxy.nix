# Caddy reverse proxy + Solitude-styled MercInfra Services Portal on port 80.
#
# Open `http://rpi/` (or `http://server/`) from any device on your Tailscale mesh
# to see a clean Solitude dashboard linking straight to every active service on
# that host — zero port numbers to memorize on your phone!
{
  config,
  lib,
  pkgs,
  hostName,
  solitude,
  ...
}:
let
  cfg = config.merc.services.reverseProxy;
  mediaEnabled = config.merc.services.mediaStack.enable or false;
  arrEnabled = mediaEnabled && (config.merc.services.mediaStack.enableArrStack or false);
  adguardEnabled = config.merc.services.adguard.enable or false;
  adguardPort = config.merc.services.adguard.webPort or 3000;
  c = solitude.colors;

  mkCard =
    {
      name,
      desc,
      port,
      tag,
    }:
    ''
      <a class="card" href="#" data-port="${toString port}">
        <div class="card-top"><span class="name">${name}</span><span class="tag">${tag}</span></div>
        <div class="desc">${desc}</div>
        <div class="port">:${toString port}</div>
      </a>
    '';

  cards =
    [
      (mkCard {
        name = "Cockpit";
        desc = "System, storage, containers & VM console";
        port = config.services.cockpit.port;
        tag = "ADMIN";
      })
    ]
    ++ lib.optionals adguardEnabled [
      (mkCard {
        name = "AdGuard Home";
        desc = "Network-wide DNS & ad blocking";
        port = adguardPort;
        tag = "DNS";
      })
    ]
    ++ lib.optionals mediaEnabled [
      (mkCard {
        name = "Jellyfin";
        desc = "Movies, TV shows & anime";
        port = 8096;
        tag = "MEDIA";
      })
      (mkCard {
        name = "Audiobookshelf";
        desc = "Audiobooks & podcasts";
        port = 8000;
        tag = "AUDIO";
      })
      (mkCard {
        name = "Navidrome";
        desc = "Music library & Subsonic streaming";
        port = 4533;
        tag = "MUSIC";
      })
      (mkCard {
        name = "Kavita";
        desc = "Books, manga & comics";
        port = 5000;
        tag = "BOOKS";
      })
    ]
    ++ lib.optionals arrEnabled [
      (mkCard {
        name = "Seerr";
        desc = "Request movies, shows & anime";
        port = 5055;
        tag = "REQUESTS";
      })
      (mkCard {
        name = "Sonarr";
        desc = "TV & anime automation";
        port = 8989;
        tag = "ARR";
      })
      (mkCard {
        name = "Radarr";
        desc = "Movie automation";
        port = 7878;
        tag = "ARR";
      })
      (mkCard {
        name = "Lidarr";
        desc = "Music automation";
        port = 8686;
        tag = "ARR";
      })
      (mkCard {
        name = "Prowlarr";
        desc = "Indexer manager";
        port = 9696;
        tag = "ARR";
      })
      (mkCard {
        name = "Bazarr";
        desc = "Subtitle automation";
        port = 6767;
        tag = "ARR";
      })
      (mkCard {
        name = "qBittorrent";
        desc = "Download client";
        port = 8080;
        tag = "DL";
      })
    ];

  portalHtml = pkgs.writeTextDir "index.html" ''
    <!doctype html>
    <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width,initial-scale=1" />
      <title>MercInfra // ${hostName}</title>
      <style>
        :root {
          --bg: ${c.bg}; --bg-alt: ${c.bgAlt}; --bg-elev: ${c.bgElevated};
          --fg: ${c.fg}; --fg-muted: ${c.fgMuted}; --fg-bright: ${c.fgBright};
          --border: ${c.border}; --accent: ${c.accent}; --ember: ${c.ember};
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
          background: var(--bg); color: var(--fg);
          font-family: Inter, system-ui, -apple-system, sans-serif;
          min-height: 100vh; padding: 2.5rem 1.25rem;
        }
        .wrap { max-width: 960px; margin: 0 auto; }
        header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 2rem; border-bottom: 1px solid var(--border); padding-bottom: 1rem; }
        h1 { font-size: 1.5rem; font-weight: 600; color: var(--fg-bright); letter-spacing: 0.02em; }
        h1 span { color: var(--ember); }
        .sub { color: var(--fg-muted); font-size: 0.875rem; font-family: "JetBrains Mono", monospace; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 1rem; }
        .card {
          display: block; text-decoration: none; color: inherit;
          background: var(--bg-alt); border: 1px solid var(--border); border-radius: 10px;
          padding: 1.15rem; transition: border-color 0.15s, background 0.15s, transform 0.15s;
        }
        .card:hover { border-color: var(--accent); background: var(--bg-elev); transform: translateY(-2px); }
        .card-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.45rem; }
        .name { font-weight: 600; color: var(--fg-bright); font-size: 1rem; }
        .tag { font-size: 0.68rem; font-family: "JetBrains Mono", monospace; padding: 0.15rem 0.45rem; border-radius: 999px; border: 1px solid var(--border); color: var(--fg-muted); }
        .desc { font-size: 0.85rem; color: var(--fg-muted); margin-bottom: 0.75rem; }
        .port { font-size: 0.75rem; font-family: "JetBrains Mono", monospace; color: var(--ember); }
      </style>
    </head>
    <body>
      <div class="wrap">
        <header>
          <h1>MercInfra <span>//</span> ${hostName}</h1>
          <div class="sub">Tailscale Service Portal</div>
        </header>
        <div class="grid">
          ${lib.concatStringsSep "\n" cards}
        </div>
      </div>
      <script>
        document.querySelectorAll('.card').forEach(a => {
          const port = a.dataset.port;
          const proto = port === '${toString config.services.cockpit.port}' ? 'http:' : window.location.protocol;
          a.href = proto + '//' + window.location.hostname + ':' + port;
        });
      </script>
    </body>
    </html>
  '';
in
{
  options.merc.services.reverseProxy = {
    enable = lib.mkEnableOption "Caddy service portal & Tailscale reverse proxy";
  };

  config = lib.mkIf cfg.enable {
    services.caddy = {
      enable = true;
      virtualHosts.":80" = {
        extraConfig = ''
          root * ${portalHtml}
          file_server
        '';
      };
    };
  };
}
