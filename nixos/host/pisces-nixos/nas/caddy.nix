{ pkgs, ... }:

let
  domain = "direct.pisces-nixos.misaka10987.fyi";
  certDir = "/etc/ssl/localhost/pisces-nixos.misaka10987.fyi";

  caddyfile = pkgs.writeText "Caddyfile" ''
    {
      auto_https disable_redirects
    }

    (common) {
      tls ${certDir}/fullchain.pem ${certDir}/key.pem
    }

    https://${domain}:18080 {
      import common
      reverse_proxy http://localhost:8080
    }

    https://${domain}:18081 {
      import common
      reverse_proxy http://localhost:8081
    }
  '';
in
{
  home.packages = [ pkgs.caddy ];

  systemd.user.services.caddy = {
    Unit = {
      Description = "Caddy HTTPS Reverse Proxy";
      After = [ "network-online.target" ];
      X-Restart-Triggers = [ "${caddyfile}" ];
    };

    Service = {
      ExecStart = "${pkgs.caddy}/bin/caddy run --config ${caddyfile} --adapter caddyfile";
      ExecReload = "${pkgs.caddy}/bin/caddy reload --config ${caddyfile} --adapter caddyfile --force";

      Restart = "on-failure";
      RestartSec = "5s";
    };

    Install.WantedBy = [ "default.target" ];
  };
}
