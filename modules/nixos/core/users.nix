# Primary user definition (`mercury`) across every host.
# Initial bootstrap password is set to "chloe" as requested.
#
# SECURITY NOTE (public repo):
# `initialPassword` is ONLY applied on initial account creation (it does NOT
# overwrite your password after you run `passwd`). After your first boot, run
# `passwd` or switch to `hashedPasswordFile = config.sops.secrets.mercury_password.path;`
# via sops-nix (see `secrets/README.md`).
{ pkgs, ... }:
{
  programs.zsh.enable = true;

  users.users.mercury = {
    isNormalUser = true;
    description = "Mercury";
    shell = pkgs.zsh;
    initialPassword = "chloe";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
      "dialout"
    ];
    # Add your public SSH key(s) here once generated so passwordless SSH works everywhere:
    # openssh.authorizedKeys.keys = [
    #   "ssh-ed25519 AAAA... mercury@Laptop"
    # ];
  };

  # Quality-of-life sudo defaults: keep 15m ticket, show asterisks isn't needed, keep env clean
  security.sudo = {
    enable = true;
    wheelNeedsPassword = true;
    extraConfig = ''
      Defaults timestamp_timeout=15
      Defaults env_keep += "EDITOR VISUAL"
    '';
  };
}
