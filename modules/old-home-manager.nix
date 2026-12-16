# --------------------------------------------------
# Конфигурация пользователя sergey
# --------------------------------------------------
{ pkgs, ... }:

let
  emacsBuild = import ./emacs.nix { inherit pkgs; };
in
{
  home-manager = {
    backupFileExtension = "backup";
    
    users.sergey = {
      home.stateVersion = "24.11";

      # настройки, прописанные в отдельных модулях
      imports = [ ./git.nix
                  ./haskell.nix
                  ./latex.nix
                  ./mime.nix
                ];

      programs.emacs = {
        enable = true;
        package = emacsBuild.user;
      };
      
      home= {
        # Установленные пакеты
        packages = with pkgs; [
          # --- Системные утилиты и файловые менеджеры ---
          axel                         # Консольный многопоточный загрузчик файлов
          hardinfo2                    # Просмотр информации о железе и бенчмарки
          lxterminal                   # Легковесный эмулятор терминала
          pcmanfm                      # Легковесный файловый менеджер
          xarchiver                    # Графический интерфейс для работы с архивами
          networkmanagerapplet         # Индикатор сети в трее (nm-applet)
          wpa_supplicant_gui           # Графический интерфейс для управления Wi-Fi подключениями

          # --- Окружение i3 WM и X11 ---          
          automirror                   # Скрипт/утилита для автоматической настройки зеркал (опционально)
          autotiling                   # Скрипт для автоматического чередования окон в i3
          dmenu                        # Динамическое меню/запускальщик для i3
          i3blocks                     # Настраиваемая статус-бар панель для i3
          lxappearance                 # Настройка тем оформления GTK, значков и шрифтов
          lxqt.lxqt-policykit          # Агент аутентификации Polkit для графических сессий
          rofi                         # Альтернативное графическое меню запуска приложений
          xkill                        # Утилита для принудительного закрытия окон мышкой
          xlayoutdisplay               # Утилита для управления конфигурацией мониторов

          # --- Темы оформления ---
          arc-theme                    # Популярная плоская тема оформления GTK
          numix-icon-theme-circle      # Круглые значки Numix Circle
          whitesur-gtk-theme           # Тема оформления в стиле macOS Big Sur
          whitesur-icon-theme          # Набор значков в стиле macOS Big Sur

          # --- Разработка и программирование ---
          cmake                        # Система автоматизации сборки проектов
          darcs                        # Система контроля версий
          golly
          wxmaxima                     # Графический интерфейс для системы компьютерной алгебры Maxima
          julia-bin                    # Язык программирования Julia (официальная бинарная сборка)
          julia-mono                   # Специализированный моноширинный шрифт для Julia
          jupyter                      # Среда интерактивных блокнотов для вычислений
          
          # --- Работа с текстом, документами ---
          evince
          qpdf                         # обработка PDF в CLI
          libreoffice                  # Полноценный офисный пакет (документы, таблицы)
          hunspell
          hunspellDicts.ru-ru
          hunspellDicts.en-us
          pandoc                       # Универсальный конвертер форматов документов

          # --- шрифты ---
          dejavu_fonts
          noto-fonts
          hasklig
          
          # --- Графика ---
          feh                          # Легковесный просмотрщик изображений и установщик обоев
          ghostscript                  # Интерпретатор языка PostScript и документов PDF
          gimp                         # Растровый графический редактор
          gnuplot                      # Программа для построения графиков и визуализации данных
          imagemagick                  # Набор консольных утилит для конвертации и обработки изображений
          inkscape                     # Векторный графический редактор
          peek                         # Запись экрана в анимированные GIF-файлы
          qview
          scrot                        # Консольная утилита для создания скриншотов
          shutter                      # Инструмент для создания и редактирования скриншотов

          # --- Мультимедиа (Аудио и Видео) ---
          alsa-tools                   # Дополнительные утилиты для звуковой подсистемы ALSA
          alsa-utils                   # Базовые утилиты настройки звука ALSA (alsamixer)
          audacity                     # Многоканальный звуковой редактор
          easyeffects
          ffmpeg                       # Набор консольных утилит для конвертации аудио и видео
          libmpeg2                     # Библиотека для декодирования видеопотоков MPEG-2
          mplayer                      # Классический консольный медиаплеер
          pavucontrol
          vlc                          # Универсальный медиаплеер
          
          # --- Сеть и Интернет ---
          chromium                     # Браузер с открытым исходным кодом
          vivaldi                      # Браузер на базе Chromium с широкими возможностями кастомизации
          yandex-disk                  # Консольный клиент синхронизации Облака Яндекса
          zoom-us                      # Клиент для видеоконференций Zoom
        ];
       
        # конфигурационные файлы оконного менеджера
        file= {
          ".config/i3/config".source = ./i3/config;
          ".config/i3/nixos-wp2.png".source = ./i3/nixos-wp2.png;
          ".config/i3blocks/conf".source = ./i3blocks/conf;
          ".config/i3status/conf".source = ./i3status/conf;
        };
      };

      fonts.fontconfig.enable	= true;
      
      # Отключить блокировку экрана xfce4-power-manager
      xfconf.settings.xfce4-power-manager = {
        "xfce4-power-manager/logind-handle-lid-switch" = true;
        "xfce4-power-manager/lock-screen-suspend-hibernate" = false;
      };
    };
  };
}
