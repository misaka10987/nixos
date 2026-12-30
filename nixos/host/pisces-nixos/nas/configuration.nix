{
  config,
  lib,
  pkgs,
  ...
}:

{
  system.stateVersion = "25.11";

  imports = [ ];

  virtualisation.podman.enable = true;

  users.users.nas = {
    isNormalUser = true;
    description = "NAS Service User";

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHCIn3YN988UNnta8NregZYgj6yFbY9HS2pUxh63m+Cq misaka10987 2025-2030"
    ];

    linger = true;
  };

  home-manager.users.nas = ./home.nix;

  networking.firewall.allowedTCPPorts = [
    10445
    13022
    18080
    18081
  ];
}
