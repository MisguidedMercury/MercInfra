# Tasteful, beginner-friendly Helix editor setup across all MercInfra hosts.
# Styled with a custom Omarchy Solitude theme and pre-wired with LSPs for
# Rust, Blood (`blood lsp`), Dart/Flutter, Python, and Nix.
{
  hostName,
  solitude,
  ...
}:
let
  c = solitude.colors;
  isLaptop = hostName == "Laptop";
in
{
  programs.helix = {
    enable = true;
    # Make Helix the default $EDITOR everywhere (especially handy over SSH on RPi/Server)
    defaultEditor = true;

    settings = {
      theme = "solitude";

      editor = {
        line-number = "relative";
        cursorline = true;
        color-modes = true;
        true-color = true;
        mouse = true;
        auto-save = true;
        auto-format = true;
        auto-pairs = true;
        bufferline = "multiple";
        popup-border = "all";
        completion-trigger-len = 1;
        idle-timeout = 200;

        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };

        indent-guides = {
          render = true;
          character = "▏";
          skip-levels = 1;
        };

        soft-wrap = {
          enable = true;
        };

        lsp = {
          display-messages = true;
          display-inlay-hints = isLaptop;
        };

        statusline = {
          left = [
            "mode"
            "spinner"
            "file-name"
            "file-modification-indicator"
          ];
          center = [ "diagnostics" ];
          right = [
            "version-control"
            "selections"
            "position"
            "file-encoding"
            "file-type"
          ];
        };
      };

      # Approachable quality-of-life bindings for someone new to modal/TUI editors
      keys.normal = {
        "C-s" = ":write";
        "C-q" = ":quit";
        "space" = {
          "w" = ":write";
          "q" = ":quit";
        };
      };
    };

    # Custom Omarchy Solitude theme for Helix
    themes.solitude = {
      "ui.background" = {
        bg = c.bg;
      };
      "ui.text" = c.fg;
      "ui.text.focus" = {
        fg = c.fgBright;
        modifiers = [ "bold" ];
      };
      "ui.cursor" = {
        fg = c.bg;
        bg = c.cursor;
      };
      "ui.cursor.match" = {
        fg = c.ember;
        modifiers = [ "bold" ];
      };
      "ui.cursorline.primary" = {
        bg = c.bgAlt;
      };
      "ui.selection" = {
        bg = c.bgElevated;
      };
      "ui.linenr" = c.color8;
      "ui.linenr.selected" = {
        fg = c.fgBright;
        modifiers = [ "bold" ];
      };
      "ui.statusline" = {
        fg = c.fg;
        bg = c.bgAlt;
      };
      "ui.statusline.inactive" = {
        fg = c.fgMuted;
        bg = c.bg;
      };
      "ui.statusline.normal" = {
        fg = c.bg;
        bg = c.accent;
        modifiers = [ "bold" ];
      };
      "ui.statusline.insert" = {
        fg = c.bg;
        bg = c.color2;
        modifiers = [ "bold" ];
      };
      "ui.statusline.select" = {
        fg = c.bg;
        bg = c.ember;
        modifiers = [ "bold" ];
      };
      "ui.popup" = {
        fg = c.fg;
        bg = c.bgAlt;
      };
      "ui.menu" = {
        fg = c.fg;
        bg = c.bgAlt;
      };
      "ui.menu.selected" = {
        fg = c.bg;
        bg = c.accent;
      };
      "ui.window" = c.border;
      "ui.virtual.indent-guide" = c.border;
      "ui.virtual.inlay-hint" = {
        fg = c.color8;
        modifiers = [ "italic" ];
      };

      "comment" = {
        fg = c.color8;
        modifiers = [ "italic" ];
      };
      "keyword" = c.ember;
      "function" = c.fgBright;
      "type" = c.color15;
      "string" = c.color2;
      "constant" = c.color11;
      "variable" = c.fg;
      "operator" = c.accent;
      "punctuation" = c.fgMuted;

      "diagnostic.error" = {
        underline = {
          color = c.ember;
          style = "curl";
        };
      };
      "diagnostic.warning" = {
        underline = {
          color = c.color11;
          style = "curl";
        };
      };
      "error" = c.ember;
      "warning" = c.color11;
      "info" = c.accent;
      "hint" = c.fgMuted;
    };

    # Language servers for Rust, Blood, Dart/Flutter, Python, and Nix
    languages = {
      language-server = {
        rust-analyzer = {
          command = "rust-analyzer";
          config.check.command = "clippy";
        };
        blood-lsp = {
          command = "blood";
          args = [ "lsp" ];
        };
        dart = {
          command = "dart";
          args = [
            "language-server"
            "--protocol=lsp"
          ];
        };
        basedpyright = {
          command = "basedpyright-langserver";
          args = [ "--stdio" ];
        };
        ruff = {
          command = "ruff";
          args = [ "server" ];
        };
        nixd = {
          command = "nixd";
        };
      };

      language = [
        {
          name = "rust";
          auto-format = true;
          language-servers = [ "rust-analyzer" ];
        }
        {
          name = "blood";
          scope = "source.blood";
          file-types = [ "blood" ];
          comment-token = "//";
          roots = [
            "package.blood"
            "workspace.blood"
            ".git"
          ];
          indent = {
            tab-width = 4;
            unit = "    ";
          };
          language-servers = [ "blood-lsp" ];
        }
        {
          name = "dart";
          auto-format = true;
          language-servers = [ "dart" ];
        }
        {
          name = "python";
          auto-format = true;
          language-servers = [
            "basedpyright"
            "ruff"
          ];
        }
        {
          name = "nix";
          auto-format = true;
          formatter = {
            command = "nixfmt";
          };
          language-servers = [ "nixd" ];
        }
      ];
    };
  };
}
