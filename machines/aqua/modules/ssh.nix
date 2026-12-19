{ config, ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      # TODO(Mindavi): disable at some point, maybe generate ssh key with yubikey as backup
      PasswordAuthentication = true;
    };
  };
}
