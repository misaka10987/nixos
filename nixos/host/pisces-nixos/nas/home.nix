{ config, pkgs, ... }:

{
  home.stateVersion = "25.11";

  imports = [
    ./sftpgo.nix
    ./samba.nix
    ./caddy.nix
    ./cf-tunnel.nix
  ];
}
