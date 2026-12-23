{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/audio.nix
    ./modules/backup.nix
    ./modules/bind.nix
    ./modules/boot.nix
    ./modules/dashboard.nix
    ./modules/disko.nix
    ./modules/fail2ban.nix
    ./modules/firewall.nix
    ./modules/grafana.nix
    ./modules/git-host.nix
    ./modules/home-assistant
    ./modules/immich.nix
    ./modules/llm.nix
    ./modules/mosquitto.nix
    ./modules/music-assistant.nix
    #./modules/nat64.nix
    ./modules/network.nix
    ./modules/nix.nix
    #./modules/owncast.nix
    ./modules/prometheus.nix
    ./modules/radicale.nix
    ./modules/rtl_433.nix
    ./modules/samba.nix
    ./modules/sops.nix
    ./modules/spotifyd.nix
    ./modules/squeezelite.nix
    ./modules/ssh.nix
    ./modules/syncthing.nix
    ./modules/traefik.nix
    ./modules/users.nix
    #./modules/virtualisation.nix
    ./modules/voice.nix
    ./modules/webdav.nix
    ./modules/wireguard.nix
    ./modules/zigbee2mqtt.nix
    #../../modules/hydra.nix
    ../../modules/iperf.nix
    ../../modules/rtl-sdr.nix
    ../../modules/sudo.nix
    ../../modules/zfs.nix
  ];

  hardware.cpu.intel.updateMicrocode = true;
  hardware.bluetooth.enable = true;

  time.timeZone = "Europe/Amsterdam";

  environment.systemPackages = with pkgs; [
    fdupes
    file
    fzf # fuzzy find
    gitFull
    hdparm
    htop
    jpeginfo # verify validity of jpegs
    jq
    parted
    ripgrep # grep
    screen
    sl
    syncthing
    tree
    usbutils
    vim
    zfs
    zip
  ];

  programs.bash.completion.enable = true;

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    # fileSystems should be determined automatically.
  };

  services.postgresql.package = pkgs.postgresql_18;

  system.stateVersion = "23.05";
}
