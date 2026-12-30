# Sensible Git defaults + Delta diff viewer (Solitude-styled) + Lazygit + GitHub CLI.
{
  lib,
  pkgs,
  hostName,
  solitude,
  ...
}:
let
  c = solitude.colors;
  isGui = builtins.elem hostName [
    "Desktop"
    "Laptop"
  ];
in
{
  programs.git = {
    enable = true;
    # gitFull includes `git-credential-libsecret` for GNOME Keyring integration
    package = lib.mkIf isGui pkgs.gitFull;
    settings = {
      user = {
        name = "Mercury";
        email = "mercury@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;
      rebase.autoStash = true;
      diff.algorithm = "histogram";
      diff.colorMoved = "default";
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      column.ui = "auto";
      branch.sort = "-committerdate";
      # Fallback credential store in GNOME Keyring for non-GitHub HTTPS remotes
      credential.helper = lib.mkIf isGui "libsecret";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      dark = true;
      line-numbers = true;
      side-by-side = false;
      minus-style = "syntax \"#2b1a18\"";
      plus-style = "syntax \"#1b2628\"";
      hunk-header-decoration-style = "${c.border} box";
      file-style = "bold ${c.fgBright}";
    };
  };

  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        theme = {
          activeBorderColor = [
            c.ember
            "bold"
          ];
          inactiveBorderColor = [ c.border ];
          selectedLineBgColor = [ c.bgElevated ];
        };
      };
    };
  };

  programs.gh = {
    enable = true;
    # Permanently wire `gh auth git-credential` into Git's config declaratively.
    # After running `gh auth login` once, `git push`/`pull` to github.com stays
    # authenticated across every NixOS rebuild (no `gh auth setup-git` needed).
    gitCredentialHelper = {
      enable = true;
      hosts = [
        "https://github.com"
        "https://gist.github.com"
      ];
    };
    settings = {
      git_protocol = "https";
      prompt = "enabled";
    };
  };

  home.packages = with pkgs; [
    git-lfs
  ];
}
