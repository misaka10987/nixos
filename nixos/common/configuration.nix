# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [
    ./user.nix
    ./kde.nix
    ./media.nix
    ./network.nix
  ];

  # enable sysrq keyboard shortcuts
  boot.kernel.sysctl."kernel.sysrq" = 1;

  environment.systemPackages = with pkgs; [
    # editor
    # use `pkgs.symlinkJoin` so that `helix` can be called as `helix` instead of `hx`
    (pkgs.symlinkJoin {
      name = "helix";
      paths = [ pkgs.helix ];
      postBuild = ''
        ln -s ${pkgs.helix}/bin/hx $out/bin/helix
      '';
    })

    home-manager
  ];
}
