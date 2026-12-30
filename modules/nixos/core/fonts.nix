# System-wide Google Fonts + Nerd Fonts + Emoji defaults.
{ pkgs, solitude, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    fontDir.enable = true;

    packages = with pkgs; [
      # Google Fonts curated stack (UI, display, code, editorial)
      (google-fonts.override {
        fonts = [
          "Inter"
          "JetBrains Mono"
          "Space Grotesk"
          "Fira Code"
          "Newsreader"
          "Plus Jakarta Sans"
        ];
      })

      # Nerd Font patched glyphs for Kitty, Starship, Fastfetch, Helix, and Noctalia
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only

      # Broad Unicode & Emoji coverage
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel.rgba = "rgb";
      defaultFonts = {
        sansSerif = [
          solitude.fonts.sans
          "Noto Color Emoji"
        ];
        serif = [
          solitude.fonts.serif
          "Noto Color Emoji"
        ];
        monospace = [
          solitude.fonts.monoNerd
          solitude.fonts.mono
          "Noto Color Emoji"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
