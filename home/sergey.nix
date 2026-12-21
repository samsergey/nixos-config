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

  # i3ConfigBase = builtins.readFile ./configs/i3/config;

  # i3ConfigLaptopExtra = ''
  #   # Предупреждение о разряженной батарее
  #   exec --no-startup-id i3-battery-popup
  # '';

  preprint = pkgs.callPackage ./modules/preprint { };
  
  minipc-programs = [];
in
{
  # ── Импорты модулей ───────────────────────────────────────────────────────
  # Каждый модуль — отдельный .nix файл с настройками соответствующей области.
  imports = [
    ./modules/git.nix        # Git: SSH-аутентификация, LFS, настройки
    ./modules/haskell.nix    # Пакеты Haskell (ghc, cabal, stack, HLS и т.д.)
    ./modules/latex.nix      # TeX Live и шрифты для LaTeX
    ./modules/mime.nix       # MIME-ассоциации (какие приложения открывают файлы)
    ./modules/i3blocks.nix       # MIME-ассоциации (какие приложения открывают файлы)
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
    
    fish = {
      enable = true;
      shellAliases = {
        llama-start  = "sudo systemctl start llama-cpp";
        llama-stop   = "sudo systemctl stop llama-cpp";
        llama-status = "systemctl status llama-cpp --no-pager";
      };
    };

    feh = {
      enable = true;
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
    i3blocks                     # Настраиваемая статус-бар панель для i3
    lxappearance                 # Настройка тем оформления GTK, значков и шрифтов
    lxqt.lxqt-policykit          # Агент аутентификации Polkit для графических сессий
    rofi                         # Альтернативное графическое меню запуска приложений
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
    # Конфигурация i3wm
    #    ".config/i3/config".source = ./configs/i3/config;
    ".config/i3/nixos-wp2.png".source = ./configs/i3/nixos-wp2.png;
    # ".config/i3blocks/conf".source = ./configs/i3blocks/conf;
    # ".config/i3status/conf".source = ./configs/i3status/conf;

    # Конфигурация Fish и терминала
    # ".config/fish/config.fish".source = ./configs/fish/config.fish;
    ".config/fish/conf.d/fish_frozen_key_bindings.fish".source = ./configs/fish/conf.d/fish_frozen_key_bindings.fish;
    ".config/fish/conf.d/fish_frozen_theme.fish".source = ./configs/fish/conf.d/fish_frozen_theme.fish;
    ".config/fish/functions/fish_prompt.fish".source = ./configs/fish/functions/fish_prompt.fish;
    ".config/fish/functions/fish_prompt_original.fish".source = ./configs/fish/functions/fish_prompt_original.fish;
    ".config/lxterminal/lxterminal.conf".source = ./configs/lxterminal/lxterminal.conf;

    # Конфигурация Emacs
    ".emacs.d/init.el".source = ./configs/emacs/init.el;
    
  };
  
  # xdg.configFile."i3/config".text =
  #   if isLaptop
  #   then lib.concatStringsSep "\n" [ i3ConfigBase i3ConfigLaptopExtra ]
  #   else i3ConfigBase;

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
  xfconf.settings.xfce4-power-manager = {
    "xfce4-power-manager/logind-handle-lid-switch" = true;
    "xfce4-power-manager/lock-screen-suspend-hibernate" = false;
  };

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
  };

  systemd.user.startServices = "sd-switch";
}
