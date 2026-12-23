{ config, lib, ... }:

{
  services.forgejo = {
    enable = false;
    database.type = "postgres";
    # TODO(Mindavi): consider moving to /storage somewhere.
    stateDir = "/var/lib/forgejo";
    lfs.enable = false;
    settings = {
      server = {
        DOMAIN = "git.home.arpa";
        ROOT_URL = "http://git.home.arpa";
        HTTP_PORT = 3900;
        SSH_PORT = lib.lists.head config.services.openssh.ports;
      };
      service.DISABLE_REGISTRATION = true;
      # TODO(Mindavi): at some point, consider enabling CI as well.
      #  For now not the most critical.
      actions = {
        ENABLED = false;
        #DEFAULT_ACTIONS_URL = "TODO(Mindavi)";
      };
    };
  };

  sops.secrets.forgejo-admin-password.owner = "forgejo";
  systemd.services.forgejo.preStart =
    let
      adminCmd = "${lib.getExe config.services.forgejo.package} admin user";
      pwd = config.sops.secrets.forgejo-admin-password;
      user = "rick";
    in
    ''
      ${adminCmd} create --admin --email "root@localhost" --username ${user} --password "$(tr -d '\n' < ${pwd.path})" || true
      ## uncomment this line to change an admin user which was already created
      # ${adminCmd} change-password --username ${user} --password "$(tr -d '\n' < ${pwd.path})" || true
    '';
}
