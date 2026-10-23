{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ];

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };
  services.pulseaudio.enable = false;
  #   services.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
  };

  environment.systemPackages = with pkgs; [
    haruna
  ];
}
