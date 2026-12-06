{ pkgs, config, ... }:
{
  services.immich = {
    enable = true;
    port = 2283;
    user = "immich";
    group = "gedeeld";
    # use traefik instead of opening firewall
    openFirewall = false;
    # let immich use the default for mediaLocation?
    database = {
      enable = true;
    };
    redis = {
      enable = true;
    };
    machine-learning.enable = true;
    mediaLocation = "/storage/documents/immich/Fotos";
  };
  # For now set this to disabled.
  services.redis.vmOverCommit = false;
}
