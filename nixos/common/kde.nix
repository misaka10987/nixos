{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  # Enable the X11 windowing system.
  services.xserver.enable = false;

  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # disable kmail, akonadi, merkuro, etc.
  programs.kde-pim.enable = false;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    discover
  ];

  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.kate
    kdePackages.filelight
    kdePackages.krunner
    kdePackages.kcalc
    kdePackages.partitionmanager
    kdePackages.yakuake

    alacritty

    haruna

    libnotify
    libinput
  ];

  programs.firefox = {
    enable = true;
    package = pkgs.firefox-devedition;
  };

  programs.thunderbird.enable = true;
}
