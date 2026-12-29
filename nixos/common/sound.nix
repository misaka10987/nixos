{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
  };
}
