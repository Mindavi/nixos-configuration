{ config, lib, ... }:

{
  # Inspired from https://github.com/NixOS/nixpkgs/blob/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6/nixos/modules/services/networking/nat.nix#L203-L213
  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = true;
    "net.ipv4.conf.default.forwarding" = true;
    "net.ipv6.conf.all.accept_ra" = 2;
    "net.ipv6.conf.default.accept_ra" = 2;
    "net.ipv6.conf.all.forwarding" = true;
    "net.ipv6.conf.default.forwarding" = true;
  };
  networking.jool = {
    enable = true;
    # Note(Mindavi): it seems we want to use nat64, not SIIT.
    # Otherwise we cannot use SLAAC et al in the local network.
    # See: https://www.cisco.com/c/en/us/support/docs/ip/network-address-translation-nat/217208-understanding-nat64-and-its-configuratio.html
    #   There is a comparison table on the webpage comparing the stateless NAT64 with stateful NAT64.

    # Maybe for connecting to internal (RF1918) (see https://www.rfc-editor.org/info/rfc6052/#section-3.1) ranges
    # SIIT would be suitable, maybe?
    nat64 = {
      default = {
        global.pool6 = "64:ff9b::/96";
      };
    };
  };
}
