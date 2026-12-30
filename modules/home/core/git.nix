# Sensible Git defaults + Delta diff viewer (Solitude-styled) + Lazygit + GitHub CLI.
{ pkgs, solitude, ... }:
let
  c = solitude.colors;
in
{
  programs.git = {
    enable = true;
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
    settings = {
      git_protocol = "https";
      prompt = "enabled";
    };
  };

  home.packages = with pkgs; [
    git-lfs
  ];
}
