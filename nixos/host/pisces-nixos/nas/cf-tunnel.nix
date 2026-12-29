{ pkgs, ... }:

{
  home.packages = [ pkgs.cloudflared ];

  systemd.user.services.cloudflared = {
    Unit = {
      Description = "Cloudflare Tunnel";
      StartLimitIntervalSec = 0;
    };

    Service = {
      Type = "simple";

      ExecStart = ''
        ${pkgs.cloudflared}/bin/cloudflared tunnel \
          --no-autoupdate run \
          --token-file %h/.secret/cloudflared.txt
      '';

      Restart = "always";
      RestartSec = "5s";
      NoNewPrivileges = true;
      UMask = "0077";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
