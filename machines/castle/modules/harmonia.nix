{ lib, config, ... }:

{
  services.harmonia.cache = {
    enable = true;
    # Generate with `nix key generate-secret --key-name example.domain.tld-2 | tee priv.pem | nix key convert-secret-to-public`
    signKeyPaths = [ config.sops.secrets."harmonia-castle".path ];
  };
}
