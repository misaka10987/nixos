{ ... }:

let
  public-dir = "/etc/ssl/localhost";
in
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

      postRun =
        let
          src = "/var/lib/acme/pisces-nixos.misaka10987.fyi";
          dst = "${public-dir}/pisces-nixos.misaka10987.fyi";
        in
        ''
          install -d -m 0755 "${dst}"

          for file in cert.pem chain.pem fullchain.pem key.pem; do
            install -m 0644 "$file" "${dst}/.$file.new"
            mv -f "${dst}/.$file.new" "${dst}/$file"
          done
        '';
    };
  };
}
