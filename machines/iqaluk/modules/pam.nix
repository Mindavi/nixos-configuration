{
  ...
}:

{
  # Inspiration from the wiki: https://wiki.nixos.org/wiki/Yubikey
  security.pam.services = {
    login.u2f.enable = true;
    sudo.u2f.enable = true;
  };
}
