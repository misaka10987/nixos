{ ... }:

{
  security.acme = {
    acceptTerms = true;

    defaults = {
      email = "misaka10987@outlook.com";
      dnsProvider = "cloudflare";
      environmentFile = "/root/cloudflare-api-token.txt";
    };

    certs."pisces-nixos.misaka10987.fyi" = {
      extraDomainNames = [
        "*.pisces-nixos.misaka10987.fyi"
      ];
    };
  };
}
