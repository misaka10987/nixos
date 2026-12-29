{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.jks = {
    isNormalUser = true;
    description = "Jiankun Su";
    extraGroups = [
      "networkmanager"
      # Enable ‘sudo’ for the user.
      "wheel"
    ];
    #     packages = with pkgs; [
    #
    #     ];
  };
}
