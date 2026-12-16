# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

let
  emacsBuild = import ./modules/emacs.nix { inherit pkgs; };
  
  flclashx = pkgs.callPackage ./pkgs/flclashx/flclashx.nix {};
  # Обёртка, которая гарантированно выставляет переменные
  # helperWrapper = pkgs.writeShellScript "flclashx-helper-wrapper" ''
  #   export FLCLASH_HELPER_OWNER_UID=1000
  #   export FLCLASH_HELPER_OWNER_GID=100
  #   export PATH=/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin
  #   export LD_LIBRARY_PATH=${flclashx}/opt/flclashx/FlClashX
  #   exec ${flclashx}/opt/flclashx/FlClashX/FlClashXHelperService "$@"
  # '';
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
#      ./modules/emacs/global.nix
#      ./modules/emacs.nix
      <home-manager/nixos>
      ./modules/home-manager.nix
    ];

  boot = {
    # Use the systemd-boot EFI boot loader.
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };

    kernelParams = ["resume=/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7"];
    resumeDevice = "/dev/disk/by-uuid/ee477b47-c37d-44ab-b3e1-c2907f77ffb7";

    supportedFilesystems = [ "cifs" ];
  };

  hardware = {
    graphics.enable = true;
  
    # Enable blueooth
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      package = pkgs.bluez;
    };
  };

  powerManagement.enable = true;

  # Настройка монтирования сетевого диска
  fileSystems."/home/sergey/Сетевая" = {
    device = "//10.5.0.5/сиасам сетевая папка";  # Путь к сетевому диску
    fsType = "cifs";                   # Тип файловой системы
    options = [
      "file_mode=0775"                  # Права на файлы
      "dir_mode=0775"                   # Права на директории
      "x-systemd.automount"             # Автоматическое монтирование при доступе
#      "noauto"                          # Не монтировать при загрузке
      "x-systemd.idle-timeout=60"       # Таймаут для размонтирования (в секундах)
    ];
  };
  
#  boot.kernelPackages = pkgs.linuxPackages_zen;

  networking = {
    hostName = "nixos";

    # Включаем NetworkManager
    networkmanager = {
      enable = true;
      wifi.backend = "wpa_supplicant";
      
      # Декларативное описание профилей соединений
      ensureProfiles.profiles = {
        # Настройка проводного соединения (eno1)
        "wired-static" = {
          connection = {
            id = "wired-static";
            type = "ethernet";
            interface-name = "eno1";
          };
          ipv4 = {
            method = "manual";
            address1 = "10.5.0.206/24,10.5.0.1"; # Формат: IP/префикс,шлюз
            dns = "1.1.1.1;8.8.8.8;";             # DNS-серверы (через точку с запятой)
          };
          ipv6 = {
            method = "disabled";
          };
        };

        # Настройка беспроводного соединения (wlp1s0) по DHCP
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
    };
  };

  networking.firewall.checkReversePath = false;
  
  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "ru_RU.UTF-8";
  console = {
     font = "cyr-sun16";
     keyMap = "ruwin_alt_sh-UTF-8";
  };
 
  # Set your time zone.
  time = {
#    timeZone = "Asia/Kamchatka";
    timeZone = "Europe/Moscow";
    hardwareClockInLocalTime = true;
  };
  
  # Enable sound.
  # sound.enable = true;
  #hardinfo.pulseaudio = {
  #  enable = false;
  #  package = pkgs.pulseaudioFull;
  #  #extraModules = [ pkgs.pulseaudio-modules-bt ];
  #};

  # Services  
  services = {

    blueman.enable = true;
    
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
    };
    
    upower.enable = false;
    
    dwm-status.settings.order = ["backlight"  "battery"];

    # Enable the X11 windowing system.
    libinput.enable = true; # touchpad support.
    displayManager = {
      defaultSession = "none+i3";
      autoLogin = {
        enable = true;
        user = "sergey";
      };
    };
    
    xserver = {
      enable = true;
      autorun = true;
      
      # desktopManager.xfce.enable = true;
      # desktopManager.plasma5.enable = true;
      
      ########################################
      #### i3 WM
      windowManager.i3.enable = true;
           
      displayManager.lightdm.enable = true;

      xkb = {
        model = "Microsoft";
        options = "grp:caps_toggle,grp_led:caps";
        #variant = "winkeys";
        layout = "us,ru";
      };
      xautolock.time = 10000;
    };
    
    gvfs.enable = true;
    printing = {
      enable = true;
      drivers = with pkgs; [ hplip pkgs.gutenprint ];
      browsing = true;
      browsedConf = ''
BrowseDNSSDSubTypes _cups,_print
BrowseLocalProtocols all
BrowseRemoteProtocols all
CreateIPPPrinterQueues All
'';                    
    };
    avahi.enable = true;
    avahi.nssmdns4 = true;
    #    emacs.enable = true;

    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        
        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 20;
        
        # Optional helps save long term battery health
        START_CHARGE_THRESH_BAT0 = 40; # 40 and bellow it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 80;  # 80 and above it stops charging
      };
    };
  };

  # systemd.services.flclashx-helper = {
  #   description = "FlClashX Helper for TUN mode";
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     ExecStart = "${helperWrapper}";
  #     Restart = "on-failure";
  #     User = "root";

  #     # Environment = [
  #     #   "FLCLASH_HELPER_OWNER_UID=1000"
  #     #   "FLCLASH_HELPER_OWNER_GID=100"
  #     #   "PATH=/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin"
  #     #   "LD_LIBRARY_PATH=${flclashx}/opt/flclashx/FlClashX"
  #     # ];

      
  #   };
  # };

  # systemd.user.services.polkit-gnome-authentication-agent-1 = {
  #   description = "polkit-gnome-authentication-agent-1";
  #   wantedBy = [ "graphical-session.target" ];
  #   wants = [ "graphical-session.target" ];
  #   after = [ "graphical-session.target" ];
  #   serviceConfig = {
  #     Type = "simple";
  #     ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
  #     Restart = "on-failure";
  #     RestartSec = 1;
  #     TimeoutStopSec = 10;
  #   };
  # };
  
# ==================================================

  programs = {
    fish.enable = true;
    nix-ld.enable = true;
  };

  # Эти шрифты может использовать root
  fonts	= {
    packages = with pkgs; [
      source-code-pro
      source-sans-pro
      source-serif-pro
    ];
    fontconfig = {
      defaultFonts = {
        serif = [ "Source Serif Pro" "DejaVu Serif" ];
        sansSerif = [ "Noto Sans" "DejaVu Sans" ];
        monospace = [ "Source Code Pro" ];
      };
    };
  };
 
  # Пакеты, установленные для всей системы (root видит только их).
  # Пакеты пользователя sergey см. в [[file:./modules/home-manager.nix]]
  environment.systemPackages =
    [ emacsBuild.system ]
    ++ (with pkgs; [
      # --- Системные утилиты и файловые менеджеры ---
      acpi                         # Мониторинг состояния батареи и ACPI событий
      btop                         # Современный и красивый монитор ресурсов
      cifs-utils                   # Утилиты для работы с сетевыми папками SMB/CIFS
      fish                         # Умная и дружелюбная командная оболочка Shell
      home-manager                 # Управление пользовательскими конфигурациями через Nix
      htop                         # Интерактивный монитор процессов
      p7zip                        # Архиватор 7-Zip
      unrar                        # Распаковщик архивов RAR
      unzip
      usbutils                     # Утилиты для работы с USB-устройствами (lsusb)
    
      # --- XFCE ---
      xfconf
      xfce4-panel                  # Панель из окружения XFCE
      xfce4-power-manager          # Менеджер управления питанием из XFCE
      xfce4-settings               # Утилиты настройки рабочего стола XFCE
      xfwm4-themes                 # Темы оформления для оконного менеджера XFWM

      # --- Системные библиотеки ---
      freeglut                     # Альтернатива библиотеке GLUT для окон OpenGL
      libGL                        # Основная библиотека OpenGL
      libGLU                       # Библиотека утилит OpenGL (GLU)
      mesa                         # Открытая реализация спецификаций графических API (OpenGL, Vulkan)
      zlib                         # Базовая библиотека сжатия данных
      zlib.dev                     # Файлы разработки (заголовки) для библиотеки zlib
      (callPackage ./pkgs/flclashx/flclashx.nix {})
    ]);

  security.wrappers.flclashx = {
    source = "${pkgs.callPackage ./pkgs/flclashx/flclashx.nix {}}/bin/flclashx";
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin,cap_net_raw+ep";
  };
  
  nixpkgs = {
    config = {
      allowBroken = true;
      allowUnfree = true;
      permittedInsecurePackages = [
        "openssl-1.1.1w"
      ];
    };
  };
    
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.sergey = {
    isNormalUser = true;
    home = "/home/sergey"; 
    extraGroups = [ "wheel" "networkmanager" "sys" "lp" ]; # Enable ‘sudo’ for the user.
    shell = "/run/current-system/sw/bin/fish";
  };
  
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "21.11"; # Did you read the comment?

  # Именование поколения
  # Для сохранения именованного поколения и защиты его от сборщика мусора
  # нужно выполнить команду 
  #
  #  nix-env -p /nix/var/nix/profiles/{name} --set /nix/var/nix/profiles/system
  #
  # подставив вместо {name} имя, указанное в system.nixos.label
    
  #system.nixos.label = "stable-2026-laptop-only";
  

}

