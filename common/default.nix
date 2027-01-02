# ============================================================================
# common/default.nix — общая системная конфигурация для всех хостов
# ============================================================================
# Этот модуль импортируется в каждый хост через commonModules в flake.nix.
# Сюда выносится всё, что одинаково для ноутбука и мини-ПК: загрузчик, сеть,
# системные пакеты, пользователи.
# ============================================================================

{ config, pkgs, ... }:

let
  # Сборка Emacs: emacsBuild.system — для системного профиля (root и все пользователи),
  # emacsBuild.user — для Home Manager (пользователь sergey).
  # Разделение позволяет root иметь базовый Emacs, а sergey — с полным набором пакетов.
  emacsBuild = import ./modules/emacs.nix { inherit pkgs; };

  # FlClashX: деривация из .deb. Используется и в systemPackages, и в security.wrappers.
  # Определена в let, чтобы оба места ссылались на один и тот же путь в /nix/store.
  # flclashx = pkgs.callPackage ./pkgs/flclashx/flclashx.nix {};
in
{
  imports = [
    ./modules/x11.nix
    ./modules/happ.nix
    ./modules/stylix.nix
  ];

  # ── Загрузчик ─────────────────────────────────────────────────────────────
  boot.loader = {
    systemd-boot = {
      enable = true;
      # Ограничение количества записей в меню загрузчика.
      # Предотвращает переполнение /boot при частых nixos-rebuild.
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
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

  # ── Сеть ──────────────────────────────────────────────────────────────────
  networking = {
    # NetworkManager — общий слой управления сетью для обеих машин.
    # Конкретные профили (Wi-Fi, статический IP) задаются в hosts/<name>/default.nix.
    networkmanager = {
      enable = true;
      wifi.backend = "wpa_supplicant";
    };

    # Отключает проверку reverse path в firewall.
    # Необходимо для корректной работы TUN-режима FlClashX (виртуальный интерфейс
    # получает трафик, который не проходит обычную проверку маршрута).
    firewall.checkReversePath = "loose";
  };

  # ── Локализация ───────────────────────────────────────────────────────────
  i18n.defaultLocale = "ru_RU.UTF-8";
  console = {
    font = "cyr-sun16";
    keyMap = "ruwin_alt_sh-UTF-8";
  };

  # Общее для всех хостов поведение аппаратных часов.
  time.hardwareClockInLocalTime = true;

  # ── Сервисы ───────────────────────────────────────────────────────────────
  # Запускает сервер Language Tools для Emacs
  services = {
    languagetool = {
      enable = true;
      port = 8081;
    };

    # GUI для Bluetooth (трей-апплет)
    blueman.enable = true;
  };

  # ── Программы ─────────────────────────────────────────────────────────────
  programs = {
    # Fish как системная оболочка.
    fish.enable = true;
    # Поддержка запуска бинарников, собранных для обычных дистрибутивов (FHS).
    nix-ld.enable = true;
    # Нужен для Home Manager
    dconf.enable = true;
  };

  # ── Системные пакеты (доступны root и всем пользователям) ─────────────────
  # Пользовательские пакеты (sergey) — см. home/sergey.nix.
  environment = {
    systemPackages = [
      emacsBuild.system
    ]
    ++ (with pkgs; [
      # Системные утилиты
      acpi
      fish
      git
      home-manager
      htop
      # flclashx # FlClashX (VPN-клиент)
      p7zip
      unrar
      unzip
      usbutils
      pciutils
      restic
      xfconf
    ]);

    etc."emacs/site-start.el".text = builtins.readFile ./configs/emacs/site-start.el;
  };

  # ── Security wrappers ─────────────────────────────────────────────────────
  # FlClashX нужны capabilities для создания TUN-интерфейса.
  # Wrapper в /run/wrappers/bin/flclashx получает cap_net_admin и cap_net_raw,
  # позволяя запускать TUN без root.
  # security.wrappers.flclashx = {
  #   source = "${flclashx}/bin/flclashx";
  #   owner = "root";
  #   group = "root";
  #   capabilities = "cap_net_admin,cap_net_raw+ep";
  # };

  # ── Nixpkgs ───────────────────────────────────────────────────────────────
  # требуется vivaldi
  nixpkgs.config.allowUnfree = true;

  # ── Пользователи ──────────────────────────────────────────────────────────
  users.users.sergey = {
    isNormalUser = true;
    home = "/home/sergey";
    extraGroups = [
      "wheel"
      "networkmanager"
      "sys"
      "lp"
    ];
    shell = "/run/current-system/sw/bin/fish";
  };

  home-manager.backupFileExtension = "hmbck";

  # ── Версия состояния ──────────────────────────────────────────────────────
  system = {
    # Именование поколения (опционально).
    # Для сохранения именованного поколения и защиты от сборщика мусора:
    #   sudo nix-env -p /nix/var/nix/profiles/{name} --set /nix/var/nix/profiles/system
    # nixos.label = "stable-26.11-tuxedo";

    # НЕ менять:
    # определяет совместимость с данными, созданными при первой установке.
    stateVersion = "21.11";
  };
}
