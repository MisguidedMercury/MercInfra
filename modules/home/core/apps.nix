# Shared GUI apps for Desktop & Laptop: Firefox (declarative policies/defaults),
# official Discord client, and Solitude-themed btop.
{
  pkgs,
  solitude,
  ...
}:
let
  c = solitude.colors;
in
{
  # ── Firefox with clean privacy, Wayland VA-API, and UX defaults ────────────
  programs.firefox = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableFirefoxAccounts = false;
      DontCheckDefaultBrowser = true;
      EnableTrackingProtection = {
        Value = true;
        Locked = false;
        Cryptomining = true;
        Fingerprinting = true;
      };
      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredPocket = false;
        Highlights = false;
      };
      # Declaratively install essential extensions
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "normal_installed";
        };
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
          installation_mode = "normal_installed";
        };
      };
    };

    profiles.mercury = {
      isDefault = true;
      settings = {
        "browser.startup.page" = 3; # Restore previous session tabs
        "browser.tabs.inTitlebar" = 1;
        "browser.toolbars.bookmarks.visibility" = "newtab";
        "general.smoothScroll" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "gfx.webrender.all" = true;
        "widget.use-xdg-desktop-portal.file-picker" = 1;
        "layout.css.prefers-color-scheme.content-override" = 0; # Dark mode default
        "font.name.sans-serif.x-western" = solitude.fonts.sans;
        "font.name.monospace.x-western" = solitude.fonts.mono;
      };
    };
  };

  # ── Official Discord Client + Utilities ────────────────────────────────────
  home.packages = with pkgs; [
    (discord.override {
      withOpenASAR = false;
      withVencord = false;
    })
  ];

  # ── btop System Monitor styled in Solitude ─────────────────────────────────
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "solitude";
      theme_background = false;
      vim_keys = true;
      rounded_corners = true;
      proc_tree = true;
    };
  };

  xdg.configFile."btop/themes/solitude.theme".text = ''
    theme[main_bg]="${c.bg}"
    theme[main_fg]="${c.fg}"
    theme[title]="${c.fgBright}"
    theme[hi_fg]="${c.ember}"
    theme[selected_bg]="${c.bgElevated}"
    theme[selected_fg]="${c.fgBright}"
    theme[inactive_fg]="${c.fgMuted}"
    theme[proc_misc]="${c.accent}"
    theme[cpu_box]="${c.border}"
    theme[mem_box]="${c.border}"
    theme[net_box]="${c.border}"
    theme[proc_box]="${c.border}"
    theme[div_line]="${c.border}"
    theme[temp_start]="${c.color2}"
    theme[temp_mid]="${c.color11}"
    theme[temp_end]="${c.ember}"
    theme[cpu_start]="${c.accent}"
    theme[cpu_mid]="${c.color2}"
    theme[cpu_end]="${c.ember}"
    theme[free_start]="${c.color10}"
    theme[free_mid]="${c.accent}"
    theme[free_end]="${c.color2}"
    theme[cached_start]="${c.color12}"
    theme[cached_mid]="${c.accent}"
    theme[cached_end]="${c.fgBright}"
    theme[available_start]="${c.color2}"
    theme[available_mid]="${c.fg}"
    theme[available_end]="${c.fgBright}"
    theme[used_start]="${c.accent}"
    theme[used_mid]="${c.color11}"
    theme[used_end]="${c.ember}"
    theme[download_start]="${c.color12}"
    theme[download_mid]="${c.accent}"
    theme[download_end]="${c.fgBright}"
    theme[upload_start]="${c.color1}"
    theme[upload_mid]="${c.color11}"
    theme[upload_end]="${c.ember}"
  '';
}
