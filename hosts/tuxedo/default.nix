{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "tuxedo";

  boot.kernelParams = ["resume=/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7"];
  boot.resumeDevice = "/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7";

  # Сетевой диск — только на ноутбуке (если так)
  fileSystems."/home/sergey/Сетевая" = {
    device = "//10.5.0.5/сиасам сетевая папка";
    fsType = "cifs";
    options = [
      "file_mode=0775"
      "dir_mode=0775"
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
    ];
  };

  networking.networkmanager.ensureProfiles.profiles = {
    "wired-static" = {
      connection = {
        id = "wired-static";
        type = "ethernet";
        interface-name = "eno1";
      };
      ipv4 = {
        method = "manual";
        address1 = "10.5.0.206/24,10.5.0.1";
        dns = "1.1.1.1;8.8.8.8;";
      };
      ipv6 = {
        method = "disabled";
      };
    };

    "wifi-dhcp" = {
      connection = {
        id = "wifi-dhcp";
        type = "wifi";
        interface-name = "wlp1s0";
      };
      ipv4 = {
        method = "auto";
      };
    };
  };
}
