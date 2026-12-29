{ ... }:

{
  services.cloudflare-ddns = {
    enable = true;

    credentialsFile = "/root/cloudflare-api-token.txt";

    domains = [
      "direct.pisces-nixos.misaka10987.fyi"
    ];

    provider = {
      ipv4 = "none";
      ipv6 = "cloudflare.trace";
    };

    proxied = "false";
    ttl = 60;
    updateCron = "@every 1m";
    deleteOnStop = false;
  };
}
