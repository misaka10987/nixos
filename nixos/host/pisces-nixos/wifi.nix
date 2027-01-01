{
  networking.networkmanager = {
    enable = true;
    ensureProfiles = {
      # Root-owned, mode 0600. Keep both values out of Git and the Nix store.
      environmentFiles = [ "/root/wifi.env" ];
      profiles.pisces-wifi = {
        connection = {
          id = "pisces-wifi";
          type = "wifi";
          permissions = "";
          autoconnect = true;
          autoconnect-priority = 100;
          autoconnect-retries = 0;
        };
        wifi = {
          mode = "infrastructure";
          ssid = "$WIFI_SSID";
        };
        wifi-security = {
          key-mgmt = "wpa-psk";
          psk = "$WIFI_PSK";
          psk-flags = 0;
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
    };
  };
}
