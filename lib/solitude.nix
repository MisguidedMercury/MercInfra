# Omarchy "Solitude" theme — single source of truth across MercInfra.
# Palette sourced from HANCORE-linux/omarchy-solitude-theme.
# Every desktop, terminal, editor, bootloader, and prompt pulls from here
# so changing a color updates the entire fleet consistently.
let
  stripHash = s: builtins.replaceStrings [ "#" ] [ "" ] s;
in
rec {
  name = "Solitude";

  # Core semantic colors (with # prefix)
  colors = {
    bg = "#101315";
    bgAlt = "#171b1e";
    bgElevated = "#1f2428";
    fg = "#cacccc";
    fgMuted = "#798186";
    fgBright = "#d9dbdc";
    accent = "#798186";
    ember = "#de6145"; # Solitude's signature warm terracotta alert/highlight
    cursor = "#cacccc";
    selectionBg = "#798186";
    selectionFg = "#101315";
    border = "#343d41";
    borderActive = "#798186";

    # Full 16-color ANSI palette from Omarchy Solitude colors.toml
    color0 = "#101315"; # black
    color1 = "#565d60"; # red (muted slate)
    color2 = "#9fa5a9"; # green (cool silver)
    color3 = "#d9dbdc"; # yellow (mist white)
    color4 = "#798186"; # blue (slate accent)
    color5 = "#aeaeae"; # magenta (ash)
    color6 = "#707070"; # cyan (graphite)
    color7 = "#cbc2be"; # white (warm stone)

    color8 = "#4b4e55"; # bright black
    color9 = "#de6145"; # bright red (terracotta ember)
    color10 = "#343d41"; # bright green (deep slate)
    color11 = "#c9c2b4"; # bright yellow (sandstone)
    color12 = "#5d6367"; # bright blue (steel)
    color13 = "#9a9a9a"; # bright magenta (fog)
    color14 = "#707070"; # bright cyan (graphite)
    color15 = "#a5aeb4"; # bright white (ice gray)
  };

  # Bare RRGGBB hex values (used by Limine bootloader, etc.)
  hex = builtins.mapAttrs (_: stripHash) colors;

  # Typography — Google Fonts stack
  fonts = {
    sans = "Inter";
    display = "Space Grotesk";
    mono = "JetBrains Mono";
    monoNerd = "JetBrainsMono Nerd Font";
    serif = "Newsreader";
    size = {
      ui = 11;
      terminal = 11;
      editor = 13;
    };
  };

  # Default bundled Solitude wallpaper (relative to flake root)
  defaultWallpaper = ../wallpapers/solitude-default.png;
}
