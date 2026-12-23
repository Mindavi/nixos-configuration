{ config, ... }:

{
  sops.defaultSopsFile = ../../../secrets/aqua.yaml;
  sops.secrets = {
    "forgejo-admin-password" = {
      owner = config.systemd.services.forgejo.serviceConfig.User;
    };
    "grafana/secret_key" = {
      owner = config.systemd.services.grafana.serviceConfig.User;
    };
    "mosquitto/monitor" = {
      owner = config.systemd.services.mosquitto.serviceConfig.User;
      group = config.systemd.services.mosquitto.serviceConfig.Group;
    };
    "samba/gedeeld" = { };
    "samba/rick" = { };
    "prometheus/homeassistant" = {
      owner = config.systemd.services.prometheus.serviceConfig.User;
    };
    "webdav" = {
      owner = config.services.webdav.user;
      group = config.services.webdav.group;
    };
  };
}
