{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  environment.systemPackages = with pkgs; [
    vscodium
    gh
    biome
  ];
}
