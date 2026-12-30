# Zed Editor — Declarative Solitude theme, Google Fonts, and built-in LSPs for:
#   - Rust         (rust-analyzer + clippy)
#   - Blood        (`blood lsp` + bundled anomalyco/blood Zed extension)
#   - Dart/Flutter (`dart language-server`)
#   - Python       (basedpyright + ruff)
#   - Nix          (nixd + nixfmt)
{
  inputs,
  pkgs,
  solitude,
  ...
}:
let
  c = solitude.colors;
in
{
  programs.zed-editor = {
    enable = true;

    # Ensure every language server & formatter is directly on Zed's PATH
    extraPackages = with pkgs; [
      rust-analyzer
      blood
      dart
      flutter
      basedpyright
      ruff
      nixd
      nil
      nixfmt
      nixfmt-tree
      package-version-server
    ];

    # Declaratively install official Zed extensions
    extensions = [
      "nix"
      "dart"
      "toml"
      "dockerfile"
      "sql"
      "html"
      "git-firefly"
    ];

    # Custom Omarchy Solitude theme built natively for Zed
    themes.solitude = {
      "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
      name = "Solitude";
      author = "MercInfra (adapted from HANCORE-linux/omarchy-solitude-theme)";
      themes = [
        {
          name = "Solitude";
          appearance = "dark";
          style = {
            "background" = c.bg;
            "surface.background" = c.bgAlt;
            "elevated_surface.background" = c.bgElevated;
            "panel.background" = c.bgAlt;
            "panel.focused_border" = c.accent;
            "border" = c.border;
            "border.variant" = c.bgElevated;
            "border.focused" = c.accent;
            "border.selected" = c.accent;
            "border.transparent" = "#00000000";

            "text" = c.fg;
            "text.muted" = c.fgMuted;
            "text.placeholder" = c.color8;
            "text.disabled" = c.color8;
            "text.accent" = c.ember;

            "icon" = c.fg;
            "icon.muted" = c.fgMuted;
            "icon.accent" = c.ember;

            "status_bar.background" = c.bg;
            "title_bar.background" = c.bg;
            "toolbar.background" = c.bg;
            "tab_bar.background" = c.bgAlt;
            "tab.inactive_background" = c.bgAlt;
            "tab.active_background" = c.bg;

            "editor.background" = c.bg;
            "editor.gutter.background" = c.bg;
            "editor.subheader.background" = c.bgAlt;
            "editor.active_line.background" = c.bgAlt;
            "editor.highlighted_line.background" = c.bgElevated;
            "editor.line_number" = c.color8;
            "editor.active_line_number" = c.fgBright;
            "editor.invisible" = c.border;
            "editor.wrap_guide" = c.border;
            "editor.active_wrap_guide" = c.accent;

            "element.background" = c.bgAlt;
            "element.hover" = c.bgElevated;
            "element.active" = c.border;
            "element.selected" = c.bgElevated;
            "ghost_element.hover" = c.bgElevated;
            "ghost_element.active" = c.border;
            "ghost_element.selected" = c.bgElevated;

            "error" = c.ember;
            "error.background" = "#2b1a18";
            "error.border" = c.ember;
            "warning" = c.color11;
            "warning.background" = "#26231c";
            "warning.border" = c.color11;
            "info" = c.accent;
            "info.background" = c.bgElevated;
            "info.border" = c.accent;
            "hint" = c.fgMuted;
            "created" = c.color2;
            "modified" = c.color11;
            "deleted" = c.ember;

            "terminal.background" = c.bg;
            "terminal.foreground" = c.fg;
            "terminal.ansi.black" = c.color0;
            "terminal.ansi.red" = c.color1;
            "terminal.ansi.green" = c.color2;
            "terminal.ansi.yellow" = c.color3;
            "terminal.ansi.blue" = c.color4;
            "terminal.ansi.magenta" = c.color5;
            "terminal.ansi.cyan" = c.color6;
            "terminal.ansi.white" = c.color7;
            "terminal.ansi.bright_black" = c.color8;
            "terminal.ansi.bright_red" = c.color9;
            "terminal.ansi.bright_green" = c.color10;
            "terminal.ansi.bright_yellow" = c.color11;
            "terminal.ansi.bright_blue" = c.color12;
            "terminal.ansi.bright_magenta" = c.color13;
            "terminal.ansi.bright_cyan" = c.color14;
            "terminal.ansi.bright_white" = c.color15;

            "players" = [
              {
                cursor = c.cursor;
                background = c.accent;
                selection = "${c.accent}44";
              }
            ];

            "syntax" = {
              "attribute" = {
                color = c.color11;
              };
              "boolean" = {
                color = c.ember;
              };
              "comment" = {
                color = c.color8;
                font_style = "italic";
              };
              "comment.doc" = {
                color = c.fgMuted;
                font_style = "italic";
              };
              "constant" = {
                color = c.color11;
              };
              "constructor" = {
                color = c.fgBright;
              };
              "function" = {
                color = c.fgBright;
              };
              "keyword" = {
                color = c.ember;
              };
              "number" = {
                color = c.color11;
              };
              "operator" = {
                color = c.accent;
              };
              "property" = {
                color = c.fg;
              };
              "punctuation" = {
                color = c.fgMuted;
              };
              "string" = {
                color = c.color2;
              };
              "string.escape" = {
                color = c.ember;
              };
              "tag" = {
                color = c.ember;
              };
              "type" = {
                color = c.color15;
              };
              "variable" = {
                color = c.fg;
              };
              "variable.special" = {
                color = c.color11;
              };
            };
          };
        }
      ];
    };

    # Sensible defaults + LSP configuration for Rust, Blood, Dart/Flutter, Python, Nix
    userSettings = {
      theme = {
        mode = "dark";
        dark = "Solitude";
        light = "Solitude";
      };

      ui_font_family = solitude.fonts.sans;
      ui_font_size = 14;
      buffer_font_family = solitude.fonts.mono;
      buffer_font_size = solitude.fonts.size.editor;
      buffer_font_features = {
        calt = true;
        liga = true;
      };

      telemetry = {
        diagnostics = false;
        metrics = false;
      };

      autosave = "on_focus_change";
      format_on_save = "on";
      ensure_final_newline_on_save = true;
      remove_trailing_whitespace_on_save = true;
      soft_wrap = "none";
      tab_size = 4;
      show_whitespaces = "selection";

      inlay_hints = {
        enabled = true;
        show_type_hints = true;
        show_parameter_hints = true;
      };

      git = {
        inline_blame = {
          enabled = true;
          delay_ms = 500;
        };
      };

      terminal = {
        shell = {
          program = "zsh";
        };
        font_family = solitude.fonts.monoNerd;
        font_size = solitude.fonts.size.terminal;
        copy_on_select = true;
      };

      # Wire every language server explicitly to its Nix-managed binary
      lsp = {
        rust-analyzer = {
          binary.path = "${pkgs.rust-analyzer}/bin/rust-analyzer";
          initialization_options = {
            check = {
              command = "clippy";
            };
            cargo = {
              allFeatures = true;
            };
          };
        };

        blood-lsp = {
          binary = {
            path = "${pkgs.blood}/bin/blood";
            arguments = [ "lsp" ];
          };
        };

        dart = {
          binary = {
            path = "${pkgs.dart}/bin/dart";
            arguments = [
              "language-server"
              "--protocol=lsp"
            ];
          };
        };

        basedpyright = {
          binary = {
            path = "${pkgs.basedpyright}/bin/basedpyright-langserver";
            arguments = [ "--stdio" ];
          };
          settings = {
            basedpyright.analysis.typeCheckingMode = "standard";
          };
        };

        ruff = {
          binary = {
            path = "${pkgs.ruff}/bin/ruff";
            arguments = [ "server" ];
          };
        };

        nixd = {
          binary.path = "${pkgs.nixd}/bin/nixd";
          settings = {
            formatting.command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
          };
        };
      };

      languages = {
        Rust = {
          tab_size = 4;
          format_on_save = "on";
          language_servers = [ "rust-analyzer" ];
        };
        Blood = {
          tab_size = 4;
          language_servers = [ "blood-lsp" ];
        };
        Dart = {
          tab_size = 2;
          format_on_save = "on";
          language_servers = [ "dart" ];
        };
        Python = {
          tab_size = 4;
          format_on_save = "on";
          language_servers = [
            "basedpyright"
            "ruff"
          ];
          formatter = [
            { code_actions = { "source.organizeImports.ruff" = true; }; }
            { language_server.name = "ruff"; }
          ];
        };
        Nix = {
          tab_size = 2;
          format_on_save = "on";
          language_servers = [
            "nixd"
            "!nil"
          ];
          formatter.external = {
            command = "${pkgs.nixfmt}/bin/nixfmt";
          };
        };
      };
    };
  };

  # Stage the official anomalyco/blood Zed extension directory locally so you can
  # activate Blood syntax highlighting in one click:
  #   Command Palette -> "zed: install dev extension" -> ~/.local/share/mercinfra/blood-zed-ext
  xdg.dataFile."mercinfra/blood-zed-ext" = {
    source = "${inputs.blood-src}/editors/zed";
    recursive = true;
  };
}
