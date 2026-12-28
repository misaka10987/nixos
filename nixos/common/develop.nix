{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ];

  environment.systemPackages = with pkgs; [
    vscodium
    gh
    biome
  ];
}
