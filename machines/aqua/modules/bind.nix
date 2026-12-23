{
  config,
  lib,
  pkgs,
  ...
}:

let
  allowedNetworks = [
    "localhost"
    "localnets"
    # Local/home network IPs
    "192.168.1.0/24"
    # Link local scope
    "fe80::/10"
    # Site local scope (also used for wireguard)
    "fc00::/7"
  ];
in
{
  networking.resolvconf.useLocalResolver = false;
  services.bind = {
    enable = true;

    # Note: by default this sets `networking.resolvconf.useLocalResolver` to true.
    # This may mean that DNS breaks on this system whenever BIND fails to start up.
    # Consider setting it to false, maybe?

    listenOnPort = 53;
    listenOnIpv6Port = 53;

    # For now just allow on any interface.
    listenOn = [ "any" ];
    listenOnIpv6 = [ "any" ];

    cacheNetworks = allowedNetworks;

    forwarders = [
      # Home router
      "192.168.1.1"
      "2a10:3781:5523::1"
      # AdGuard DNS
      "94.140.14.14"
      "94.140.15.15"
      # AdGuard DNS IPv6
      "2a10:50c0::ad1:ff"
      "2a10:50c0::ad2:ff"
    ];

    # To be able to forward to the addresses that are being determined by the DHCP server
    # in OpenWrt, disable DNSSEC for now. Maybe only for the .lan zone in the future?
    extraOptions = ''
      dnssec-validation no;
      response-policy {
        zone "rpz.blocklist.com";
      };
    '';

    extraConfig = ''
      logging {
          category default { default_syslog; };
          category queries { default_syslog; };
          category query-errors { default_syslog; };
          category config { default_syslog; };
          category resolver { default_syslog; };
      };
    '';

    # split horizon example: https://github.com/lopsided98/nixos-config/blob/b000df92c20d79a58d56f755ff8af2cabb69b090/modules/config/dns.nix
    zones = {
      # https://www.rfc-editor.org/rfc/rfc8375.html
      "home.arpa" = {
        master = true;
        allowQuery = allowedNetworks;
        file = pkgs.writeText "zone-home.arpa" ''
          $TTL 2h
          $ORIGIN home.arpa.
          @               IN      SOA     ns1.home.arpa.   hostmaster.home.arpa. (
                                          2026122301  ; serial number
                                          3h          ; refresh
                                          15m         ; update retry
                                          3w          ; expiry
                                          1h          ; minimum / negative cache TTL
                                          )
          ; name server RR for the domain
                          IN      NS      ns1.home.arpa.

          ns1             IN      AAAA    fd37:191a:d082:555::1
          ns2             IN      AAAA    fd37:191a:d082:555::1d20:9486
          aqua            IN      AAAA    fd37:191a:d082:555::1
          calendar        IN      AAAA    fd37:191a:d082:555::1
          dashboard       IN      AAAA    fd37:191a:d082:555::1
          git             IN      AAAA    fd37:191a:d082:555::1
          grafana         IN      AAAA    fd37:191a:d082:555::1
          hass            IN      AAAA    fd37:191a:d082:555::1
          hass-local      IN      AAAA    2a10:3781:5523:0:aaa1:59ff:fe2f:c49c
          home-assistant  IN      AAAA    fd37:191a:d082:555::1
          hydra           IN      AAAA    fd37:191a:d082:555::1
          music-assistant IN      AAAA    fd37:191a:d082:555::1
          mass-local      IN      AAAA    2a10:3781:5523:0:aaa1:59ff:fe2f:c49c
          photos          IN      AAAA    fd37:191a:d082:555::1
          prometheus      IN      AAAA    fd37:191a:d082:555::1
          syncthing       IN      AAAA    fd37:191a:d082:555::1
          traefik         IN      AAAA    fd37:191a:d082:555::1
          zigbee2mqtt     IN      AAAA    fd37:191a:d082:555::1

          nixos-asus      IN      AAAA    fd37:191a:d082:555::2
          castle          IN      AAAA    fd37:191a:d082:555::1d20:9486
          nix-cache       IN      AAAA    fd37:191a:d082:555::1d20:9486

          ; static DHCP lease
          slzb-06         IN      A       192.168.1.23
        '';

        slaves = [
          "any"
        ];

        # TODO(Mindavi): use update-policy instead of this option.
        #   https://bind9.readthedocs.io/en/latest/chapter7.html#dynamic-update-security
        # Allow for dynamic DNS by updating the config at runtime.
        # extraConfig = ''
        #   allow-update { 127.0.0.0/24; ::1; };
        # '';
      };

      "rpz.blocklist.com" = {
        master = true;
        allowQuery = [ "localhost" ];
        slaves = [
          "none"
        ];
        file = pkgs.fetchurl {
          # https://github.com/hagezi/dns-blocklists
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@37522026.353.29390/rpz/pro.txt";
          hash = "sha256-ltB1sAmNETMris0Te5L7BMxBWgFrmuRLZ1EdSaP8zSs=";
        };
      };
    };
  };
  systemd.services.bind.serviceConfig = {
    # For some reason, bind crashes on first startup.
    # To be done is figure out what the reason is and fix it better, but for now just allow a few restarts.
    # Note: Restart option is in nixpkgs now: https://github.com/NixOS/nixpkgs/pull/568072
    RestartSec = 15;
    RestartSteps = 5;
    RestartMaxDelaySec = "15min";
  };

  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];
}
