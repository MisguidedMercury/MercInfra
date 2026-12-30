# Umbriel + Noctalia full native Wayland stack (Laptop host):
# - Umbriel Wayland compositor + xdg-desktop-portal-umbriel
# - Noctalia Shell
# - Noctalia Greeter (greetd) styled in Omarchy Solitude + Google Fonts
# - Luciole native Wayland file manager
#
# Kept cleanly isolated in its own module so swapping to a custom compositor
# (e.g., a future DenialWM-inspired project) is a one-line import change.
{
  pkgs,
  solitude,
  ...
}:
let
  c = solitude.colors;
in
{
  imports = [ ./common.nix ];

  # Umbriel compositor + portal integration + session desktop entry for greetd
  programs.umbriel.enable = true;

  # Noctalia Shell system-level integration
  programs.noctalia.enable = true;

  # Luciole native Wayland file manager (part of the Noctalia family)
  programs.luciole.enable = true;

  # Noctalia Greeter (greetd) styled declaratively with the Solitude palette
  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordless-sync-users = [ "mercury" ];

    settings = {
      session.default = "umbriel";
      user.default = "mercury";

      appearance = {
        scheme = "Synced";
        theme_mode = "dark";
        password_style = "default";
        font_family = solitude.fonts.sans;
        corner_radius_scale = 1.0;

        palette = {
          primary = c.accent;
          on_primary = c.bg;
          secondary = c.color2;
          on_secondary = c.bg;
          tertiary = c.ember;
          on_tertiary = c.bg;
          error = c.ember;
          on_error = c.bg;
          surface = c.bg;
          on_surface = c.fg;
          surface_variant = c.bgAlt;
          on_surface_variant = c.fgMuted;
          outline = c.border;
          shadow = c.bg;
          hover = c.bgElevated;
          on_hover = c.fgBright;
        };

        wallpaper = {
          path = "${solitude.defaultWallpaper}";
          fill_mode = "crop";
          blur = 0.25;
          tint = 0.25;
        };
      };

      clock = {
        enabled = true;
        position = "above-panel";
        time_format = "{:%H:%M}";
        date_format = "%A, %b %d";
      };

      keyboard = {
        layout = "us";
      };
    };
  };

  # Useful Wayland desktop helpers for Umbriel/Noctalia
  environment.systemPackages = with pkgs; [
    grim
    slurp
    swappy
    imv
    mpv
  ];
}
