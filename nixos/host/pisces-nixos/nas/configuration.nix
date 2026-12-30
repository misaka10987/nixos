{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Restrict REDIRECT to the NAS itself, never traffic routed through it.
  smbRedirects = {
    iptables = [
      "10.0.0.0/8"
      "172.16.0.0/12"
      "192.168.0.0/16"
    ];
    ip6tables = [
      "fc00::/7"
      "fe80::/10"
    ];
  };
  redirectRules =
    operation:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        tool: sources:
        lib.concatMapStringsSep "\n" (
          source:
          "${tool} -w -t nat ${operation} PREROUTING -s ${source} -m addrtype --dst-type LOCAL -p tcp --dport 445 -j REDIRECT --to-ports 10445"
          + lib.optionalString (operation == "-D") " 2>/dev/null || true"
        ) sources
      ) smbRedirects
    );
in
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
        journalmatch = "_SYSTEMD_USER_UNIT=samba.service SYSLOG_IDENTIFIER=nas-samba-audit-64";
        # Capture the trusted journal tag suffix as <CIDR> so Fail2ban
        # normalizes <IP6> before counting failures and issuing bans.
        # Samba event 4625 is a failed logon. Match the server-reported address
        # before any client-controlled names. The last colon separates the port.
        failregex = ''^\S+ nas-samba-audit-<CIDR>\[\d+\]:\s*\{"timestamp": "[^"]+", "type": "Authentication", "Authentication": \{"version": \{[^}]+\}, "eventId": 4625, [^}]*?"remoteAddress": "ipv6:(?!::1:\d+")<IP6>:\d+"'';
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

  networking.firewall.extraCommands = redirectRules "-A";
  networking.firewall.extraStopCommands = redirectRules "-D";

  networking.firewall.allowedTCPPorts = [
    10445
    13022
    18080
    18081
  ];
}
