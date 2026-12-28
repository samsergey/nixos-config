# ============================================================================
# hosts/tuxedo/default.nix — конфигурация ноутбука TUXEDO
# ============================================================================
# Этот модуль импортируется в flake.nix как хост-специфичный для tuxedo.
# Здесь только то, что уникально для ноутбука:
# Всё остальное (загрузчик, сеть, X11/i3, шрифты, системные пакеты,
# пользователи) — в common/default.nix.
# ============================================================================

{ config, pkgs, ... }:

let
  hostname = "tuxedo";
  nix-config-path = ".#${hostname}";
    
  restic-repo = "/run/media/sergey/TOSHIBA EXT/restic-tuxedo";
  restic-home-cmd = "sudo restic -r \"${restic-repo}\"";

  # Предупреждение о разряженной батарее
  i3-battery-popup = pkgs.callPackage ./pkgs/i3-battery-popup { };
in
{
  # ── Импорты ───────────────────────────────────────────────────────────────
  # hardware-configuration.nix генерируется на этой машине командой
  # `nixos-generate-config --show-hardware-config` и НИКОГДА не шарится
  # между хостами (описывает конкретное железо).
  imports = [
    ./modules/llama-cpp.nix
    ./hardware-configuration.nix
  ];

  # ── Архитектура ───────────────────────────────────────────────────────────
  # Задаётся в хосте, а не в flake.nix, чтобы каждый хост объявлял свою
  # архитектуру независимо (позволяет добавить хост с aarch64-linux и т.д.).
  nixpkgs.hostPlatform = "x86_64-linux";

  # ── Имя хоста ─────────────────────────────────────────────────────────────
  networking.hostName = hostname;
  
  # ── Часовой пояс ──────────────────────────────────────────────────────────
  # Общее поведение аппаратных часов (time.hardwareClockInLocalTime) остаётся
  # в common/default.nix.
  # time.timeZone = "Europe/Moscow";
  time.timeZone = "Asia/Kamchatka";

  # ── Гибернация ────────────────────────────────────────────────────────────
  # resumeDevice и kernelParams "resume=..." указывают, куда сохраняется
  # образ памяти при гибернации. UUID раздела swap уникален для этой машины.
  boot = {
    kernelParams = ["resume=/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7"];
    resumeDevice = "/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7";
    
    # CIFS нужен для монтирования сетевого диска (см. hosts/tuxedo/default.nix).
    supportedFilesystems = [ "cifs" ];
  };

  # Управление питанием (совместимо с TLP ниже).
  powerManagement.enable = true;
  
  # ── Сервисы ──────────────────────────────────────────────────
  services = {   
    # ── Поведение при закрытии крышки ───────────────────────────────────────
    # Приостановка (suspend) при закрытии крышки.
    # Ранее xfce4-power-manager пытался блокировать экран и выдавал предупреждение;
    # после отключения upower (в common/default.nix) и настройки logind проблема исчезла.
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
    };

    # ── Поддержка тачпада ───────────────────────────────────────────────────
    libinput.enable = true;

    # ── Управление питанием ──────────────────────────────────  
    tlp = {
      enable = true;
      settings = {
        # Governor: performance на AC, powersave на батарее.
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        # Energy Performance Policy: power на батарее, performance на AC.
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

        # Ограничение частоты CPU на батарее (20% от максимума).
        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 20;

        # Пороги зарядки батареи: начинать при 40%, останавливать при 80%.
        # Продлевает срок службы батареи, избегая полного заряда/разряда.
        START_CHARGE_THRESH_BAT0 = 40;
        STOP_CHARGE_THRESH_BAT0 = 80;
      };
    };

    # GUI для Bluetooth (трей-апплет)
    blueman.enable = true;

    # UPower отключён: при включении xfce4-power-manager начинал перехватывать
    # события крышки и пытаться блокировать экран, что вызывало всплывающее
    # предупреждение «Ни один из инструментов блокировки экрана не был запущен».
    # (Актуально для ноутбука; на мини-ПК без крышки также безопасно.)
    upower.enable = false;

    # ── Печать ──────────────────────────────────────────────────────────────
    printing = {
      enable = true;
      drivers = with pkgs; [
        hplip
        pkgs.gutenprint
      ];
      browsing = true;
      browsedConf = ''
BrowseDNSSDSubTypes _cups,_print
BrowseLocalProtocols all
BrowseRemoteProtocols all
CreateIPPPrinterQueues All
'';
    };

    # Avahi (mDNS/DNS-SD) — обнаружение сетевых принтеров и сервисов.
    avahi = {
      enable = true; 
      nssmdns4 = true;
    };
  };

  # ── Сетевой диск CIFS ─────────────────────────────────────────────────────
  # Монтирует сетевую папку с сервера 10.5.0.5.
  # x-systemd.automount — монтирование по требованию (при первом доступе).
  # x-systemd.idle-timeout=60 — размонтирование через 60 секунд простоя.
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

  # ── Сетевые профили NetworkManager ────────────────────────────────────────
  # Декларативное описание профилей подключения.
  # NetworkManager включён в common/default.nix, здесь — только конкретные
  # профили для этой машины.
  networking.networkmanager.ensureProfiles = {
    
    environmentFiles = [ "/etc/nixos/secrets/wifi.env" ];

    profiles = {
      # Проводное соединение со статическим IP.
      "wired-static" = {
        connection = {
          id = "wired-static";
          type = "ethernet";
          interface-name = "eno1";       # имя проводного интерфейса
        };
        ipv4 = {
          method = "manual";
          address1 = "10.5.0.206/24,10.5.0.1";  # IP/префикс,шлюз
          dns = "1.1.1.1;8.8.8.8;";             # DNS-серверы (через точку с запятой)
        };
        ipv6 = {
          method = "disabled";
        };
      };
      
      # Беспроводное соединение по DHCP.
      "wifi-dhcp" = {
        connection = {
          id = "wifi-dhcp";
          type = "wifi";
          interface-name = "wlp1s0";     # имя Wi-Fi интерфейса
        };
        ipv4 = {
          method = "auto";
        };
      };
      
      "Redmi Note 12S" = {
        connection = { id = "Redmi Note 12S"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "Redmi Note 12S"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_REDMI"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
      
      "Oecumene" = {
        connection = { id = "Oecumene"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "Oecumene"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_OECUMENE"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
      
      "DIR-620 1" = {
        connection = { id = "DIR-620 1"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "DIR-620 1"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_DIR620"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
      
      "AntiRetreat_Smart" = {
        connection = { id = "AntiRetreat_Smart"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "AntiRetreat_Smart"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_ANTIRETREAT"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
      
      "Vulcanarium_cafe" = {
        connection = { id = "Vulcanarium_cafe"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "Vulcanarium_cafe"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_VULCANARIUM"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
      
      "Vulkan41" = {
        connection = { id = "Vulkan41"; type = "wifi"; };
        wifi = { mode = "infrastructure"; ssid = "Vulkan41"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$PSK_VULKAN41"; };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
    };
  };
  
  programs = {
    fish= {    
      shellAliases = {
        nixos-switch = "sudo nixos-rebuild switch --flake ${hostname}";
        nixos-build  = "sudo nixos-rebuild build --flake ${hostname}";
        nixos-test   = "sudo nixos-rebuild test --flake ${hostname}";

        restic-home         = "${restic-home-cmd}";
        restic-home-update  = "${restic-home-cmd} backup /home/sergey --tag updated";
        restic-snapshots    = "${restic-home-cmd} snapshots";
        restic-home-restore = "${restic-home-cmd} restore latest ";
      };
    };

    i3lock = {
      enable = true;
      package = pkgs.i3lock-color;
    };
  };

  environment = {
    systemPackages = with pkgs; [
      xfce4-power-manager
      i3-battery-popup
      cifs-utils
    ];
  };
}
