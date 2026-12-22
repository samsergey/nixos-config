# ============================================================================
# home/sergey.nix — пользовательская конфигурация Home Manager для sergey
# ============================================================================
# Импортируется в flake.nix как home-manager.users.sergey.
# Содержит всё, что относится к пользовательскому окружению:
#   - программы и пакеты (доступны только sergey)
#   - конфигурационные файлы (i3, i3blocks, i3status)
#   - настройки шрифтов, xfconf
#   - подключение модулей (git, haskell, latex, mime)
#
# Системные пакеты (доступные root и всем пользователям) — см. common/default.nix.
# ============================================================================

{ config, pkgs, lib, osConfig, ... }:

let
  # Сборка Emacs для пользователя: emacsBuild.user — с полным набором пакетов
  # (программирование, LaTeX, Haskell и т.д.).
  # emacsBuild.system (базовая сборка для root) используется в common/default.nix.
  emacsBuild = import ../common/modules/emacs.nix { inherit pkgs; };

  # Перемещение рабочих пространств для одного и двух мониторов
  monitor-scripts = pkgs.callPackage ./modules/i3/monitor-scripts { };

  # Предупреждение о разряженной батарее
  i3-battery-popup = pkgs.callPackage ./modules/i3/i3-battery-popup { };

  isLaptop = osConfig.networking.hostName == "tuxedo";

  # Определения специфические для ноутбука
  tuxedo-programs = [
    monitor-scripts
    i3-battery-popup
  ];

  preprint = pkgs.callPackage ./modules/preprint { };
  
  minipc-programs = [];
in
{
  # ── Импорты модулей ───────────────────────────────────────────────────────
  # Каждый модуль — отдельный .nix файл с настройками соответствующей области.
  imports = [
    # Базовые
    ./modules/git.nix
    ./modules/mime.nix
    # Окружение
    ./modules/i3.nix
    ./modules/fish.nix
    # Научный стек (переопределяет пакеты)
    ./modules/haskell.nix
    ./modules/latex.nix
  ];

  # Версия состояния Home Manager.
  # НЕ менять: определяет совместимость с данными пользователя.
  home.stateVersion = "24.11";

  # ── Emacs ─────────────────────────────────────────────────────────────────
  # programs.emacs — модуль Home Manager. Устанавливает Emacs с пакетами
  # из emacsBuild.user и генерирует конфигурацию.
  programs = {
    emacs = {
      enable = true;
      package = emacsBuild.user;
    };
    
    feh = {
      enable = true;
    };

    rofi = {
      enable = true;
      theme = "${pkgs.rofi}/share/rofi/themes/fancy.rasi";
    };
  };

  services = {
    network-manager-applet.enable = false;
    blueman-applet.enable = false;

    screen-locker = {
      enable = true;

      # Команда блокировки. -n оставляет i3lock на переднем плане.
      lockCmd = lib.concatStringsSep " " [
  "${pkgs.i3lock-color}/bin/i3lock-color"
  "--nofork"
  "--color=002b36"

  "--clock"
  "--indicator"
  "--radius=100"
  "--ring-width=8"

  "--inside-color=002b36ff"
  "--ring-color=268bd2ff"
  "--line-uses-inside"
  "--keyhl-color=2aa198ff"
  "--bshl-color=dc322fff"

  "--insidever-color=002b36ff"
  "--ringver-color=b58900ff"
  "--insidewrong-color=002b36ff"
  "--ringwrong-color=dc322fff"

  "--time-color=eee8d5ff"
  "--date-color=93a1a1ff"
  "--verif-color=eee8d5ff"
  "--wrong-color=dc322fff"
      ];
      
      # Передать блокировщику задержку перехода в suspend.
      xss-lock.extraOptions = [ "--transfer-sleep-lock" ];
      
      # Автоматическая блокировка после бездействия.
      #xautolock.enable = true;
      #inactiveInterval = 15; # минут
    };
  };
  
  # ── Пользовательские пакеты ───────────────────────────────────────────────
  # Устанавливаются в профиль пользователя sergey (не видны root и другим).
  home.packages = with pkgs; [
    # ── Системные утилиты и файловые менеджеры ──
    axel                         # Консольный многопоточный загрузчик файлов
    hardinfo2                    # Просмотр информации о железе и бенчмарки
    lxterminal                   # Легковесный эмулятор терминала
    pcmanfm                      # Легковесный файловый менеджер
    xarchiver                    # Графический интерфейс для работы с архивами

    # ── Сеть и Wi-Fi ──
    networkmanagerapplet         # Индикатор сети в трее (nm-applet)
    wpa_supplicant_gui           # Графический интерфейс для управления Wi-Fi

    # ── Окружение i3 WM и X11 ──
    automirror                   # Автоматическая настройка зеркал (опционально)
    autotiling                   # Автоматическое чередование окон в i3
    dmenu                        # Динамическое меню/запускальщик для i3
    #i3blocks                     # Настраиваемая статус-бар панель для i3
    # lxappearance                 # Настройка тем оформления GTK, значков и шрифтов
    lxqt.lxqt-policykit          # Агент аутентификации Polkit для графических сессий
    xkill                        # Принудительное закрытие окон мышкой
    xlayoutdisplay               # Управление конфигурацией мониторов
    xtitle

    # ── Темы оформления ──
    numix-icon-theme-circle      # Круглые значки Numix Circle
    xfce4-icon-theme
    paper-icon-theme
    elementary-xfce-icon-theme

    # ── Разработка и программирование ──
    cmake                        # Система автоматизации сборки проектов
    darcs                        # Система контроля версий
    golly                        # Клеточные автоматы (игра/исследование)
    wxmaxima                     # Графический интерфейс для Maxima (CAS)
    julia-bin                    # Язык программирования Julia (бинарная сборка)
    julia-mono                   # Моноширинный шрифт для Julia
    jupyter                      # Среда интерактивных блокнотов для вычислений

    # ── Работа с текстом и документами ──
    evince                       # Просмотрщик документов PDF, PostScript и др.
    qpdf                         # Обработка PDF в CLI
    libreoffice                  # Полноценный офисный пакет (документы, таблицы)
    hunspell                     # Проверка орфографии
    hunspellDicts.ru-ru          # Русский словарь Hunspell
    hunspellDicts.en-us          # Английский словарь Hunspell
    pandoc                       # Универсальный конвертер форматов документов

    # ── Шрифты ──
    dejavu_fonts                 # DejaVu (широкое покрытие Unicode)
    noto-fonts                   # Noto (широкое покрытие Unicode)
    hasklig                      # Шрифт с лигатурами для Haskell

    # ── Графика ──
    ghostscript                  # Интерпретатор PostScript и PDF
    gimp                         # Растровый графический редактор
    gnuplot                      # Построение графиков и визуализация данных
    imagemagick                  # Консольные утилиты для обработки изображений
    inkscape                     # Векторный графический редактор
    peek                         # Запись экрана в анимированные GIF-файлы
    qview                        # Быстрый просмотрщик изображений
    scrot                        # Консольная утилита для создания скриншотов
    shutter                      # Инструмент для создания и редактирования скриншотов
    preprint

    # ── Мультимедиа (аудио и видео) ──
    alsa-tools                   # Дополнительные утилиты ALSA
    alsa-utils                   # Базовые утилиты настройки звука ALSA (alsamixer)
    audacity                     # Многоканальный звуковой редактор
    easyeffects                  # Обработка звука (эквалайзер, эффекты)
    ffmpeg                       # Конвертация аудио и видео
    libmpeg2                     # Библиотека декодирования MPEG-2
    mplayer                      # Классический консольный медиаплеер
    pavucontrol                  # Графический менеджер звука (PulseAudio/PipeWire)
    vlc                          # Универсальный медиаплеер

    # ── Сеть и Интернет ──
    chromium                     # Браузер с открытым исходным кодом
    vivaldi                      # Браузер на базе Chromium с кастомизацией
    yandex-disk                  # Клиент синхронизации Облака Яндекса
    zoom-us                      # Клиент для видеоконференций Zoom

    # ── LLM ──
    llama-cpp
    jq
    
  ] ++ (if isLaptop then tuxedo-programs else minipc-programs);

  # ── Конфигурационные файлы ─────────────────────────────────────────────
  home.file = {
    ".config/lxterminal/lxterminal.conf".source = ./configs/lxterminal/lxterminal.conf;

    # Конфигурация Emacs
    ".emacs.d/init.el".source = ./configs/emacs/init.el;
    
  };
  
  home.sessionVariables = {
    ICC = "$HOME/nixos-config/home/modules/preprint/icc";
  };
  
  # ── Шрифты (fontconfig для пользователя) ──────────────────────────────────
  # Включает управление fontconfig в Home Manager: шрифты из home.packages
  # становятся доступны приложениям пользователя через fontconfig.
  fonts.fontconfig.enable = true;

  # ── Xfconf: настройки xfce4-power-manager ─────────────────────────────────
  # Отключает перехват событий крышки со стороны xfce4-power-manager
  # и попытки блокировать экран.
  # logind-handle-lid-switch = true: обработка крышки передаётся systemd-logind
  #   (поведение при закрытии крышки задаётся в hosts/tuxedo/default.nix).
  # lock-screen-suspend-hibernate = false: xfce4-power-manager не пытается
  #   блокировать экран при suspend/hibernate (устраняет предупреждение
  #   «Ни один из инструментов блокировки экрана не был запущен»).
  xfconf.settings = {
    xfce4-power-manager = {
      "xfce4-power-manager/logind-handle-lid-switch" = true;
      "xfce4-power-manager/lock-screen-suspend-hibernate" = false;
    };

    xsettings = {
      "Net/ThemeName" = "Adwaita-dark";
      "Net/IconThemeName" = "elementary-Xfce-dark";
      "Gtk/CursorThemeName" = "Paper";
    };
  };

  gtk = {
    enable = true;

    theme = {
      name = "Adwaita-dark";
    };
    
    iconTheme = {
      name = "elementary-Xfce-dark";
    };
    
    gtk4.theme = null;
  };
  
  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
  };

  systemd.user.startServices = "sd-switch";
}
