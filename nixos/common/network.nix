{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ];

  programs.clash-verge = {
    enable = true;

    group = "wheel";

    tunMode = true;

    autoStart = false;

    serviceMode = true;
  };
}
