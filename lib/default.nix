{
  inputs,
  self,
}:
let
  solitude = import ./solitude.nix;

  # Common overlay applied to every host so custom packages (e.g. `pkgs.blood`)
  # are available seamlessly anywhere in NixOS or Home Manager modules.
  mercOverlay = final: prev: {
    blood = final.callPackage ../pkgs/blood { };
  };

  # Shared specialArgs injected into every NixOS and Home Manager module
  mkSpecialArgs = hostName: {
    inherit inputs self hostName solitude;
  };

  # Shared Home Manager base configuration attached to NixOS hosts
  mkHomeManagerModule =
    {
      hostName,
      homeModules,
    }:
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hm-bak";
        extraSpecialArgs = mkSpecialArgs hostName;
        users.mercury = {
          imports = [
            ../modules/home/core
          ]
          ++ homeModules;
        };
      };
    };
in
{
  inherit solitude mercOverlay;

  # Builder for standard x86_64 NixOS hosts (Desktop, Laptop, Server)
  mkHost =
    {
      hostName,
      system ? "x86_64-linux",
      modules ? [ ],
      homeModules ? [ ],
    }:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = mkSpecialArgs hostName;
      modules = [
        {
          nixpkgs.overlays = [ mercOverlay ];
          networking.hostName = hostName;
        }
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        ../modules/nixos/core
        (mkHomeManagerModule { inherit hostName homeModules; })
      ]
      ++ modules;
    };

  # Builder for Raspberry Pi 5 (aarch64-linux) using nvmd/nixos-raspberrypi
  # for official vendor kernel, firmware, and multi-generation kernelboot.
  mkRpiHost =
    {
      hostName,
      modules ? [ ],
      homeModules ? [ ],
    }:
    inputs.nixos-raspberrypi.lib.nixosSystem {
      specialArgs = (mkSpecialArgs hostName) // {
        nixos-raspberrypi = inputs.nixos-raspberrypi;
      };
      modules = [
        {
          nixpkgs.overlays = [ mercOverlay ];
          networking.hostName = hostName;
        }
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        ../modules/nixos/core
        (mkHomeManagerModule { inherit hostName homeModules; })
      ]
      ++ modules;
    };
}
