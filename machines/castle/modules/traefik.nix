{
  lib,
  config,
  ...
}:
let
  webport = 80;
in
{
  services.traefik = {
    enable = true;
    staticConfigOptions = {
      log.level = "INFO";
      entryPoints = {
        web = {
          address = ":${toString webport}";
          # https://doc.traefik.io/traefik/routing/routers/#entrypoints
          # If not specified, HTTP routers will accept requests from all EntryPoints in the list of default EntryPoints.
          asDefault = true;
        };
      };
      accesslog = true;
    };
    dynamicConfigOptions = {
      http = {
        ### Harmonia
        routers.harmonia = {
          rule = "Host(`nix-cache.home.arpa`)";
          service = "harmonia";
        };
        services.harmonia = {
          loadBalancer.servers = [
            {
              url = "http://localhost:5000";
            }
          ];
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [
    webport
  ];
}
