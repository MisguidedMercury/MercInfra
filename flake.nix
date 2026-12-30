{
  description = "MercInfra — Mercury's Endgame NixOS Infrastructure (Desktop, Laptop, RPi 5, Server)";

  # Binary caches for fast builds (especially Raspberry Pi 5 vendor kernel)
  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
  };

  inputs = {
    # Rolling nixpkgs-unstable gives us latest kernels (Intel Arc B570 Xe driver),
    # COSMIC desktop, and up-to-date dev toolchains.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Raspberry Pi 5 support (vendor kernel, firmware, multi-gen kernelboot)
    nixos-raspberrypi = {
      url = "github:nvmd/nixos-raspberrypi/main";
    };

    # Blood source (pinned for Zed extension grammar/assets)
    blood-src = {
      url = "github:anomalyco/blood";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    let
      mercLib = import ./lib { inherit inputs self; };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        let
          bloodPkg = pkgs.callPackage ./pkgs/blood { };

          installerApp = pkgs.writeShellApplication {
            name = "merc-install";
            runtimeInputs = with pkgs; [
              coreutils
              gawk
              gnugrep
              gnused
              git
              util-linux
              parted
              cryptsetup
              btrfs-progs
              dosfstools
              pciutils
              systemd
              inputs.disko.packages.${system}.disko
            ];
            text = builtins.readFile ./scripts/install.sh;
          };
        in
        {
          formatter = pkgs.nixfmt-tree;

          packages = {
            blood = bloodPkg;
            installer = installerApp;
            default = installerApp;
          };

          apps = {
            install = {
              type = "app";
              program = "${installerApp}/bin/merc-install";
              meta.description = "Automated MercInfra Live ISO installer (Disko + Btrfs + LUKS)";
            };
            default = {
              type = "app";
              program = "${installerApp}/bin/merc-install";
              meta.description = "Automated MercInfra Live ISO installer";
            };
          };

          devShells.default = pkgs.mkShell {
            name = "mercinfra-shell";
            packages = with pkgs; [
              nixd
              nil
              nixfmt-tree
              sops
              age
              ssh-to-age
              git
              gh
              nh
              bloodPkg
            ];
          };
        };

      flake = {
        lib = mercLib;
        overlays.default = mercLib.mercOverlay;

        nixosConfigurations = {
          # Gaming & browsing workstation — Ryzen 5 5600X + Intel Arc B570 + COSMIC
          Desktop = mercLib.mkHost {
            hostName = "Desktop";
            system = "x86_64-linux";
            modules = [
              ./hosts/Desktop
            ];
          };

          # Daily driver, dev machine & light gaming — i5-11500H + RTX 3050 Ti + COSMIC
          Laptop = mercLib.mkHost {
            hostName = "Laptop";
            system = "x86_64-linux";
            modules = [
              ./hosts/Laptop
            ];
            homeModules = [
              ./modules/home/dev
            ];
          };

          # Raspberry Pi 5 8GB (offsite initially) — Portable Media Stack + AdGuard + Cockpit
          RPi = mercLib.mkRpiHost {
            hostName = "RPi";
            modules = [
              ./hosts/RPi
            ];
          };

          # Future x86_64 Home Server — Drop-in host ready to take over Media Stack + VMs
          Server = mercLib.mkHost {
            hostName = "Server";
            system = "x86_64-linux";
            modules = [
              ./hosts/Server
            ];
          };
        };
      };
    };
}
