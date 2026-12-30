# Home Manager desktop profile for Laptop:
# - Umbriel Wayland compositor
# - Noctalia Shell (styled with custom Solitude palette + Google Fonts)
# - Luciole native Wayland file manager
{
  solitude,
  ...
}:
let
  c = solitude.colors;
in
{
  # ── Umbriel Wayland Compositor ─────────────────────────────────────────────
  programs.umbriel = {
    enable = true;
    settings = {
      general = {
        autostart = [ "noctalia" ];
        xwayland_native_resolution = true;
        focus_on_activate = true;
      };

      environment = {
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        SDL_VIDEODRIVER = "wayland";
      };

      layout = {
        gap = 6;
      };

      input = {
        keyboard = {
          layout = "us";
        };
      };

      # Clean laptop lid behavior (adjust eDP-1 if `umbriel outputs` reports another connector)
      events = {
        lid_close = "umbriel msg output-disable eDP-1";
        lid_open = "umbriel msg output-enable eDP-1";
      };

      # Ergonomic default keybindings
      keybinds = {
        "Mod+Return" = "spawn kitty";
        "Mod+E" = "spawn luciole";
        "Mod+B" = "spawn firefox";
        "Mod+D" = "spawn noctalia msg panel-toggle launcher";
        "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
        "Mod+Q" = "window-close";
        "Mod+F" = "window-fullscreen";
      };
    };
  };

  # ── Noctalia Shell (Solitude palette + Google Fonts) ───────────────────────
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # Disable build-time validation so upstream config schema evolutions never
    # block a rebuild while still shipping clean declarative defaults.
    checkConfig = false;

    settings = {
      shell = {
        font = solitude.fonts.sans;
        mono_font = solitude.fonts.monoNerd;
      };
      theme = {
        mode = "dark";
        source = "custom";
        custom = "Solitude";
      };
      wallpaper = {
        directory = "/home/mercury/Pictures/Wallpapers";
      };
    };

    # Custom Omarchy Solitude palette registered directly in Noctalia Shell
    customPalettes.Solitude = {
      dark = {
        mPrimary = c.accent;
        mOnPrimary = c.bg;
        mSecondary = c.color2;
        mOnSecondary = c.bg;
        mTertiary = c.ember;
        mOnTertiary = c.bg;
        mError = c.ember;
        mOnError = c.bg;
        mSurface = c.bg;
        mOnSurface = c.fg;
        mSurfaceVariant = c.bgAlt;
        mOnSurfaceVariant = c.fgMuted;
        mOutline = c.border;
        mShadow = c.bg;
        mHover = c.bgElevated;
        mOnHover = c.fgBright;
      };
    };
  };

  # ── Luciole Native Wayland File Manager ────────────────────────────────────
  programs.luciole = {
    enable = true;
    checkConfig = false;
  };

  # Make Luciole the default directory handler on Laptop
  xdg.mimeApps.defaultApplications = {
    "inode/directory" = "luciole.desktop";
  };
}
