# Zsh + Starship (Solitude theme) + modern CLI tools + sensible aliases & defaults.
{
  lib,
  hostName,
  solitude,
  ...
}:
let
  c = solitude.colors;
  isLaptop = hostName == "Laptop";
in
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
      extended = true;
    };

    # Sensible ergonomic aliases across NixOS, CLI, Git, Tailscale, Dev, and Systemd
    shellAliases = {
      # ── NixOS / MercInfra management ───────────────────────────────────────
      rebuild = "nh os switch ~/MercInfra";
      nrs = "nh os switch ~/MercInfra";
      nrt = "nh os test ~/MercInfra";
      nrb = "nh os boot ~/MercInfra";
      nru = "cd ~/MercInfra && nix flake update && nh os switch ~/MercInfra";
      ncg = "nh clean all --keep-since 7d --keep 5";
      nsearch = "nh search";
      mconf = if isLaptop then "zed ~/MercInfra" else "hx ~/MercInfra";

      # ── Modern CLI replacements & navigation ───────────────────────────────
      ls = "eza --icons --group-directories-first";
      ll = "eza -la --icons --git --group-directories-first";
      la = "eza -a --icons --group-directories-first";
      lt = "eza --tree --level=2 --icons --group-directories-first";
      cat = "bat --paging=never";
      grep = "rg";
      find = "fd";
      top = "btop";
      htop = "btop";
      ff = "fastfetch";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      mkdir = "mkdir -pv";
      cp = "cp -iv";
      mv = "mv -iv";
      rm = "rm -I";

      # ── Git shortcuts ──────────────────────────────────────────────────────
      g = "git";
      gs = "git status -sb";
      ga = "git add";
      gaa = "git add --all";
      gc = "git commit";
      gcm = "git commit -m";
      gp = "git push";
      gpl = "git pull --rebase";
      gd = "git diff";
      gds = "git diff --staged";
      gl = "git log --oneline --graph --decorate -n 20";
      gco = "git checkout";
      gsw = "git switch";
      gb = "git branch -vv";
      lg = "lazygit";

      # ── Tailscale & MercInfra Fleet SSH ────────────────────────────────────
      ts = "tailscale status";
      tsip = "tailscale ip -4";
      tsup = "sudo tailscale up";
      ssh-desktop = "ssh mercury@desktop";
      ssh-laptop = "ssh mercury@laptop";
      ssh-rpi = "ssh mercury@rpi";
      ssh-server = "ssh mercury@server";

      # ── Systemd, Disk & Network diagnostics ────────────────────────────────
      sc = "sudo systemctl";
      scu = "systemctl --user";
      jctl = "journalctl -xeu";
      df = "df -h";
      du = "du -h -d 1";
      ports = "ss -tulanp";
      myip = "curl -fsSL https://ifconfig.me && echo";
    }
    // lib.optionalAttrs isLaptop {
      # ── Development shortcuts (Laptop) ─────────────────────────────────────
      b = "blood";
      br = "blood run";
      bt = "blood test";
      bc = "blood check";
      cr = "cargo run";
      ct = "cargo test";
      cck = "cargo check";
      ccl = "cargo clippy";
      fl = "flutter";
      flr = "flutter run";
      flt = "flutter test";
      py = "python3";
      uvr = "uv run";
    };

    initContent = ''
      # Sensible keybindings (Home, End, Delete, Ctrl+Left/Right)
      bindkey '^[[H' beginning-of-line
      bindkey '^[[F' end-of-line
      bindkey '^[[3~' delete-char
      bindkey '^[[1;5C' forward-word
      bindkey '^[[1;5D' backward-word

      # Case-insensitive tab completion & menu selection
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':completion:*' menu select

      # Show OS summary cleanly on interactive login shells (optional: comment out if preferred)
      # fastfetch
    '';
  };

  # Starship prompt styled in Omarchy Solitude
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = true;
      command_timeout = 1000;
      format = "$username$hostname$directory$git_branch$git_status$rust$python$dart$nix_shell$cmd_duration$line_break$character";

      username = {
        show_always = false;
        style_user = "bold ${c.fgMuted}";
        format = "[$user]($style)@";
      };

      hostname = {
        ssh_only = true;
        style = "bold ${c.ember}";
        format = "[$hostname]($style) ";
      };

      directory = {
        style = "bold ${c.fgBright}";
        truncation_length = 3;
        truncate_to_repo = true;
      };

      git_branch = {
        symbol = " ";
        style = "${c.accent}";
        format = "[$symbol$branch]($style) ";
      };

      git_status = {
        style = "${c.ember}";
        format = "([$all_status$ahead_behind]($style) )";
      };

      nix_shell = {
        symbol = " ";
        style = "${c.color2}";
        format = "[$symbol$state]($style) ";
      };

      rust = {
        symbol = " ";
        style = "${c.ember}";
        format = "[$symbol$version]($style) ";
      };

      python = {
        symbol = " ";
        style = "${c.color11}";
        format = "[$symbol$version]($style) ";
      };

      dart = {
        symbol = " ";
        style = "${c.color15}";
        format = "[$symbol$version]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "${c.fgMuted}";
        format = "took [$duration]($style) ";
      };

      character = {
        success_symbol = "[❯](bold ${c.fgBright})";
        error_symbol = "[❯](bold ${c.ember})";
      };
    };
  };

  # Fuzzy finder, smart `cd`, better `cat`, and automatic per-project dev shells
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultOptions = [
      "--height=45%"
      "--layout=reverse"
      "--border=rounded"
      "--color=bg+:${c.bgElevated},bg:${c.bg},spinner:${c.ember},hl:${c.ember}"
      "--color=fg:${c.fg},header:${c.fgMuted},info:${c.accent},pointer:${c.ember}"
      "--color=marker:${c.ember},fg+:${c.fgBright},prompt:${c.accent},hl+:${c.ember}"
    ];
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd cd" ];
  };

  programs.bat = {
    enable = true;
    config = {
      style = "numbers,changes,header";
      theme = "ansi";
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
}
