# ============================================================================
# common/default.nix — общая системная конфигурация для всех хостов
# ============================================================================
# Этот модуль импортируется в каждый хост через commonModules в flake.nix.
# Сюда выносится всё, что одинаково для ноутбука и мини-ПК: загрузчик, сеть,
# X11/i3, TLP, шрифты, системные пакеты, пользователи.
#
# ============================================================================

{ config, pkgs, ... }:

let
  # Сборка Emacs: emacsBuild.system — для системного профиля (root и все пользователи),
  # emacsBuild.user — для Home Manager (пользователь sergey).
  # Разделение позволяет root иметь базовый Emacs, а sergey — с полным набором пакетов.
  emacsBuild = import ./modules/emacs.nix { inherit pkgs; };

  # FlClashX: деривация из .deb. Используется и в systemPackages, и в security.wrappers.
  # Определена в let, чтобы оба места ссылались на один и тот же путь в /nix/store.
  flclashx = pkgs.callPackage ./pkgs/flclashx/flclashx.nix {};
  qwenGguf = pkgs.callPackage ./pkgs/qwen2.5-gec-7b/default.nix {};
in
{
  # ── Загрузчик ─────────────────────────────────────────────────────────────
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        # Ограничение количества записей в меню загрузчика.
        # Предотвращает переполнение /boot при частых nixos-rebuild.
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };

    # CIFS нужен для монтирования сетевого диска (см. hosts/tuxedo/default.nix).
    supportedFilesystems = [ "cifs" ];
  };

  # ── Оборудование ──────────────────────────────────────────────────────────
  hardware = {
    # Графические драйверы и OpenGL.
    graphics.enable = true;

    # Bluetooth: включён для обеих машин.
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      package = pkgs.bluez;
    };
  };

  # Управление питанием (совместимо с TLP ниже).
  powerManagement.enable = true;

  # ── Сеть ──────────────────────────────────────────────────────────────────
  networking = {
    # NetworkManager — общий слой управления сетью для обеих машин.
    # Конкретные профили (Wi-Fi, статический IP) задаются в hosts/<name>/default.nix.
    networkmanager = {
      enable = true;
      wifi.backend = "wpa_supplicant";
    };
  };

  # Отключает проверку reverse path в firewall.
  # Необходимо для корректной работы TUN-режима FlClashX (виртуальный интерфейс
  # получает трафик, который не проходит обычную проверку маршрута).
  networking.firewall.checkReversePath = false;

  # ── Локализация ───────────────────────────────────────────────────────────
  i18n.defaultLocale = "ru_RU.UTF-8";
  console = {
     font = "cyr-sun16";
     keyMap = "ruwin_alt_sh-UTF-8";
  };

  # Общее для всех хостов поведение аппаратных часов.
  time.hardwareClockInLocalTime = true;

  # ── Сервисы ───────────────────────────────────────────────────────────────  
  services = {
    # GUI для Bluetooth (трей-апплет).
    blueman.enable = true;

    # UPower отключён: при включении xfce4-power-manager начинал перехватывать
    # события крышки и пытаться блокировать экран, что вызывало всплывающее
    # предупреждение «Ни один из инструментов блокировки экрана не был запущен».
    # (Актуально для ноутбука; на мини-ПК без крышки также безопасно.)
    upower.enable = false;

    # Порядок элементов в статус-баре dwm-status.
    dwm-status.settings.order = ["backlight" "battery"];

    # Display Manager: автологин в i3 без экрана входа.
    displayManager = {
      defaultSession = "none+i3";
      autoLogin = {
        enable = true;
        user = "sergey";
      };
    };

    # ── X11 / i3 ────────────────────────────────────────────────────────────
    xserver = {
      enable = true;
      autorun = true;
      windowManager.i3.enable = true;
      displayManager.lightdm.enable = true;

      # Раскладка: переключение Caps Lock, индикатор Caps Lock.
      xkb = {
        model = "Microsoft";
        options = "grp:caps_toggle,grp_led:caps";
        layout = "us,ru";
      };

      # Таймаут xautolock (10000 секунд ≈ 2.8 часа).
      xautolock.time = 10000;
    };

    # Виртуальная файловая система GNOME (для pcmanfm и других GTK-приложений).
    gvfs.enable = true;

    # ── Печать ──────────────────────────────────────────────────────────────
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

    # Avahi (mDNS/DNS-SD) — обнаружение сетевых принтеров и сервисов.
    avahi.enable = true;
    avahi.nssmdns4 = true;
  };

  # configuration.nix (NixOS)
  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp;  # или llama-cpp-vulkan
    settings = {
      host = "127.0.0.1";
      port = 8080;
       model ="${qwenGguf}/share/models/qwen2.5-gec-7b.Q4_K_M.gguf";
      ctx-size = 2048;
      temp = 0.2;
    };
  };
  
  # ── Программы ─────────────────────────────────────────────────────────────
  programs = {
    # Fish как системная оболочка.
    fish = {
      enable = true;
      # Добавляем путь к профилю Home Manager в $PATH.
      # Это обходной путь: при useUserPackages = true пакеты Home Manager
      # должны быть в /etc/profiles/per-user/sergey/bin, но из-за конфликта
      # каталогов они оказались в /nix/var/nix/profiles/per-user/sergey/profile/bin.
      # fish_add_path не добавляет дубликаты при повторном вызове.
      shellInit = ''
        fish_add_path /nix/var/nix/profiles/per-user/sergey/profile/bin
      '';
    };

    # Поддержка запуска бинарников, собранных для обычных дистрибутивов (FHS).
    nix-ld.enable = true;
  };

  # ── Шрифты (системные, доступны root и всем пользователям) ────────────────
  fonts = {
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

  # ── Системные пакеты (доступны root и всем пользователям) ─────────────────
  # Пользовательские пакеты (sergey) — см. home/sergey.nix.
  environment.systemPackages =
    [ emacsBuild.system ]
    ++ (with pkgs; [
      # Системные утилиты
      acpi
      btop
      cifs-utils
      fish
      git            # нужен для nixos-rebuild --flake (flake видит только Git-файлы)
      home-manager
      htop
      p7zip
      unrar
      unzip
      usbutils

      # XFCE-компоненты (панель, настройки, менеджер питания)
      xfconf
      xfce4-panel
      xfce4-power-manager
      xfce4-settings
      xfwm4-themes

      # Системные библиотеки (OpenGL, сжатие)
      freeglut
      libGL
      libGLU
      mesa
      zlib
      zlib.dev

      # FlClashX (VPN-клиент)
      flclashx

      # LLAMA 
      llama-cpp
    ]);

  # ── Security wrappers ─────────────────────────────────────────────────────
  # FlClashX нужны capabilities для создания TUN-интерфейса.
  # Wrapper в /run/wrappers/bin/flclashx получает cap_net_admin и cap_net_raw,
  # позволяя запускать TUN без root.
  security.wrappers.flclashx = {
    source = "${flclashx}/bin/flclashx";
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin,cap_net_raw+ep";
  };

  # ── Nixpkgs ───────────────────────────────────────────────────────────────
  nixpkgs = {
    config = {
      allowBroken = true;
      allowUnfree = true;
      # openssl-1.1.1w требуется некоторыми старыми пакетами (например, zoom-us).
      permittedInsecurePackages = [ "openssl-1.1.1w" ];
    };
  };

  # ── Пользователи ──────────────────────────────────────────────────────────
  users.users.sergey = {
    isNormalUser = true;
    home = "/home/sergey";
    extraGroups = [ "wheel" "networkmanager" "sys" "lp" ];
    shell = "/run/current-system/sw/bin/fish";
  };

  # ── Версия состояния ──────────────────────────────────────────────────────
  # НЕ менять: определяет совместимость с данными, созданными при первой установке.
  system.stateVersion = "21.11";

  # Именование поколения (опционально):
  # system.nixos.label = "stable-26.05-tuxedo";
  # Для сохранения именованного поколения и защиты от сборщика мусора:
  #   sudo nix-env -p /nix/var/nix/profiles/{name} --set /nix/var/nix/profiles/system
}
