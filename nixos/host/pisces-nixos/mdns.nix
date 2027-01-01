{
  services.avahi = {
    enable = true;
    openFirewall = true;
    nssmdns4 = true;

    # Advertise the host as pisces-nixos.local on the local network.
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };
}
