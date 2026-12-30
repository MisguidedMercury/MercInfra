# Kitty terminal emulator styled authentically with the Omarchy Solitude palette
# and Google Fonts (JetBrainsMono Nerd Font).
{ solitude, ... }:
let
  c = solitude.colors;
in
{
  programs.kitty = {
    enable = true;
    shellIntegration.enableZshIntegration = true;

    font = {
      name = solitude.fonts.monoNerd;
      size = solitude.fonts.size.terminal;
    };

    settings = {
      # ── Solitude Color Palette ─────────────────────────────────────────────
      background = c.bg;
      foreground = c.fg;
      cursor = c.cursor;
      cursor_text_color = c.bg;
      selection_background = c.selectionBg;
      selection_foreground = c.selectionFg;
      url_color = c.ember;

      active_border_color = c.accent;
      inactive_border_color = c.border;
      active_tab_foreground = c.fgBright;
      active_tab_background = c.bgElevated;
      inactive_tab_foreground = c.fgMuted;
      inactive_tab_background = c.bgAlt;
      tab_bar_background = c.bg;

      color0 = c.color0;
      color1 = c.color1;
      color2 = c.color2;
      color3 = c.color3;
      color4 = c.color4;
      color5 = c.color5;
      color6 = c.color6;
      color7 = c.color7;
      color8 = c.color8;
      color9 = c.color9;
      color10 = c.color10;
      color11 = c.color11;
      color12 = c.color12;
      color13 = c.color13;
      color14 = c.color14;
      color15 = c.color15;

      # ── Ergonomic Visual & UX Defaults ─────────────────────────────────────
      background_opacity = "0.94";
      window_padding_width = 10;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      scrollback_lines = 10000;
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
      cursor_shape = "beam";
      cursor_blink_interval = 0;
      copy_on_select = "clipboard";
      strip_trailing_spaces = "smart";
      detect_urls = true;
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+enter" = "new_window_with_cwd";
      "ctrl+shift+w" = "close_window";
      "ctrl+equal" = "change_font_size all +1.0";
      "ctrl+minus" = "change_font_size all -1.0";
      "ctrl+0" = "change_font_size all 0";
    };
  };
}
