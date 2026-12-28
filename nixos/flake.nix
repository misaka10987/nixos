{
  description = "A very basic flake";

  inputs = {
    #     nixpkgs.url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixos-unstable&shallow=1";
    # nixpkgs.url = "git+https://mirrors.nju.edu.cn/git/nixpkgs.git?ref=nixos-unstable&shallow=1";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      lanzaboote,
    }:
    let
      nix-config = { ... }: {
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        nixpkgs.config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.orion = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./state-version.nix

          ./host/orion/configuration.nix

          lanzaboote.nixosModules.lanzaboote

          ({ pkgs, lib, ... }: {

            environment.systemPackages = [
              # For debugging and troubleshooting Secure Boot.
              pkgs.sbctl
            ];

            # Lanzaboote currently replaces the systemd-boot module.
            # This setting is usually set to true in configuration.nix
            # generated at installation time. So we force it to false
            # for now.
            boot.loader.systemd-boot.enable = lib.mkForce false;

            boot.lanzaboote = {
              enable = true;
              pkiBundle = "/var/lib/sbctl";
            };
          })

          ./common/configuration.nix
        ];
      };

      nixosConfigurations."pisces-nixos" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./state-version.nix

          nix-config

          ./host/pisces-nixos/configuration.nix
        ];
      };
    };
}
