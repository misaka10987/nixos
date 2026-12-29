{ config, pkgs, ... }:

{
  home.stateVersion = "25.11";

  imports = [
    ./sftpgo.nix
    ./caddy.nix
  ];
}
