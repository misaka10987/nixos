{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ];

  services.openssh = {
    enable = true;

    ports = [ 10022 ];
    openFirewall = true;

    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AuthenticationMethods = "publickey";
      PermitRootLogin = "no";
      PubkeyAuthentication = true;
    };
  };

  users.users.jks.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHCIn3YN988UNnta8NregZYgj6yFbY9HS2pUxh63m+Cq misaka10987 2025-2030"
  ];
}
