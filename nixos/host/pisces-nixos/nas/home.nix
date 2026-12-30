{ config, pkgs, ... }:

{
  home.stateVersion = "25.11";

  home.packages = [ pkgs.bun ];
  home.file."server/nas-passwd" = {
    source = ./nas-passwd.ts;
    executable = true;
  };

  imports = [
    ./sftpgo.nix
    ./samba.nix
    ./caddy.nix
    ./cf-tunnel.nix
  ];
}
