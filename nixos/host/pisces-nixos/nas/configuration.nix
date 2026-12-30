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

  # Apply bans on the host, before pasta forwards TCP to the rootless container.
  services.fail2ban = {
    enable = true;
    jails.sshd.enabled = false;
    jails.nas-samba = {
      filter.Definition = {
        journalmatch = "_SYSTEMD_USER_UNIT=samba.service SYSLOG_IDENTIFIER=nas-samba-audit";
        # Samba event 4625 is a failed logon. Match the server-reported address
        # before any client-controlled names. The last colon separates the port.
        failregex = ''^\S+ nas-samba-audit\[\d+\]:\s*\{"timestamp": "[^"]+", "type": "Authentication", "Authentication": \{"version": \{[^}]+\}, "eventId": 4625, [^}]*?"remoteAddress": "ipv6:<IP6>:\d+"'';
      };
      settings = {
        port = "10445";
        protocol = "tcp";
        usedns = "no";
        maxretry = 5;
        findtime = "10m";
        bantime = "1h";
      };
    };
  };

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
