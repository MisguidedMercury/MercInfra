# sops-nix secrets scaffold.
# Public-repo safe: defaults to disabled so fresh Live ISO installs succeed with
# zero secrets required. Once you generate your age key and create
# `secrets/secrets.yaml` (see `secrets/README.md`), flip `merc.sops.enable = true`.
{ config, lib, ... }:
let
  cfg = config.merc.sops;
in
{
  options.merc.sops = {
    enable = lib.mkEnableOption "sops-nix encrypted secrets management";
    defaultSopsFile = lib.mkOption {
      type = lib.types.path;
      default = ../../../secrets/secrets.yaml;
      description = "Path to the encrypted SOPS YAML secrets file.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = cfg.defaultSopsFile;
      # Automatically derive the machine's age decryption key from its SSH host key
      age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      age.generateKey = true;

      # Example secrets — uncomment once added to `secrets/secrets.yaml`:
      # secrets.tailscale_authkey = { };
      # secrets.mercury_password_hash.neededForUsers = true;
    };
  };
}
