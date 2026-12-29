{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  programs.clash-verge = {
    enable = true;

    group = "wheel";

    tunMode = true;

    autoStart = false;

    serviceMode = true;
  };
}
