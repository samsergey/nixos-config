{
  osConfig,
  pkgs,
  lib,
  config,
  ...
}:

let
  isLaptop = osConfig.networking.hostName == "tuxedo";

  primary = if isLaptop then "eDP-1" else "HDMI-1";
  nonprimary = if isLaptop then "HDMI-1" else "HDMI-2";

  ws0 = " 0  ";
  ws1 = " 1  ";
  ws2 = " 2  ";
  ws3 = " 3 󰖟 ";
  ws4 = " 4  ";
  ws5 = " 5  ";
  ws6 = " 6  ";
  ws7 = " 7  ";
  ws8 = " 8  ";
  ws9 = " 9 ";
in
{
  xsession.windowManager.i3 = {
    enable = true;

    config = {
      modifier = "Mod4";
      terminal = "lxterminal";

      # Устанавливаются Stylix
      
      # # ── Шрифты ──────────────────────────────────────────────────────────
      # fonts = {
      #   names = [ "Font Awesome" "Source Code Pro" ];
      #   size = 13.0;
      # };

      # # ── Цвета окон ──────────────────────────────────────────────────────
      # colors = {
      #   focused = {
      #     border = "#586e75";
      #     background = "#dedede";
      #     text = "#000000";
      #     indicator = "#268bd2";
      #     childBorder = "#586e75";
      #   };
      #   focusedInactive = {
      #     border = "#073642";
      #     background = "#ededed";
      #     text = "#93a1a1";
      #     indicator = "#002b36";
      #     childBorder = "#073642";
      #   };
      #   unfocused = {
      #     border = "#002b36";
      #     background = "#002b36";
      #     text = "#586e75";
      #     indicator = "#002b36";
      #     childBorder = "#002b36";
      #   };
      #   urgent = {
      #     border = "#dc322f";
      #     background = "#dc322f";
      #     text = "#fdf6e3";
      #     indicator = "#dc322f";
      #     childBorder = "#dc322f";
      #   };
      # };

      # ── Правила окон ────────────────────────────────────────────────────
      window = {
        border = 1;
        commands = [
          {
            criteria = {
              class = ".*";
            };
            command = "border pixel 1";
          }
        ];
      };

      # ── Рабочие пространства ────────────────────────────────────────────
      workspaceOutputAssign = [
        {
          workspace = ws0;
          output = nonprimary;
        }
        {
          workspace = ws1;
          output = primary;
        }
        {
          workspace = ws2;
          output = nonprimary;
        }
        {
          workspace = ws3;
          output = nonprimary;
        }
        {
          workspace = ws4;
          output = nonprimary;
        }
        {
          workspace = ws5;
          output = primary;
        }
        {
          workspace = ws6;
          output = primary;
        }
        {
          workspace = ws7;
          output = primary;
        }
        {
          workspace = ws8;
          output = primary;
        }
        {
          workspace = ws9;
          output = primary;
        }
      ]; # при необходимости можно указать привязку к выходам

      # ── Строка состояния ────────────────────────────────────────────────
      bars = [
        ({
          position = "top";
          extraConfig = "output primary";
          statusCommand = "${pkgs.i3blocks}/bin/i3blocks -c ~/.config/i3blocks/top";
          fonts = {
            names = [ "Font Awesome" ];
            size = 14.0;
          };
          colors = {
            background = "#140010";
            statusline = "#aaaaaa";
            separator = "#ffffff";
            focusedWorkspace = {
              border = "#4c7899";
              background = "#285577";
              text = "#ffffff";
            };
            activeWorkspace = {
              border = "#333333";
              background = "#5f676a";
              text = "#ffffff";
            };
            inactiveWorkspace = {
              border = "#333333";
              background = "#222222";
              text = "#ff4500";
            };
            urgentWorkspace = {
              border = "#2f343a";
              background = "#900000";
              text = "#ffffff";
            };
          };
        } // config.stylix.targets.i3.exportedBarConfig)

        ({
          position = "top";
          extraConfig = "output nonprimary";
          statusCommand = "${pkgs.i3blocks}/bin/i3blocks -c ~/.config/i3blocks/top-nonprim";
          trayOutput = "primary";
          fonts = {
            names = [ "Noto Sans" ];
            size = 14.0;
          };
          colors = {
            background = "#140010";
            statusline = "#aaaaaa";
            separator = "#ffffff";
            focusedWorkspace = {
              border = "#4c7899";
              background = "#285577";
              text = "#ffffff";
            };
            activeWorkspace = {
              border = "#333333";
              background = "#5f676a";
              text = "#ffffff";
            };
            inactiveWorkspace = {
              border = "#333333";
              background = "#222222";
              text = "#ff4500";
            };
            urgentWorkspace = {
              border = "#2f343a";
              background = "#900000";
              text = "#ffffff";
            };
          };
        } // config.stylix.targets.i3.exportedBarConfig)
      ];

      # ── Привязки клавиш ─────────────────────────────────────────────────
      keybindings = {
        # Перезагрузка/перезапуск
        "Mod4+Shift+c" = "reload";
        "Mod4+Shift+r" = "restart";
        "Mod4+Shift+l" = "exec ${pkgs.systemd}/bin/loginctl lock-session";

        # Запуск приложений
        "Mod4+Return" = "exec lxterminal";
        "Mod4+w" = "exec vivaldi";
        "Mod4+e" = "exec emacsclient -c";
        "Mod4+Home" = "exec pcmanfm";
        "Mod4+o" = "exec libreoffice";
        "Mod4+m" = "exec wxmaxima";
        "Print" = "exec scrot";
        "Menu" = "exec rofi -show drun -lines 3 -width 20 -bw 1 -font 'sans 16'";
        "Shift+Menu" = "exec rofi -show run -lines 3 -width 20 -bw 1 -font 'sans 16'";
        "Mod4+d" = "exec rofi -show run -lines 3 -width 20 -bw 1 -font 'sans 16'";

        # Фокус
        "Mod4+Left" = "focus left";
        "Mod4+Down" = "focus down";
        "Mod4+Up" = "focus up";
        "Mod4+Right" = "focus right";

        # Перемещение окон
        "Mod4+j" = "move left";
        "Mod4+k" = "move down";
        "Mod4+l" = "move up";
        "Mod4+semicolon" = "move right";

        # Разделение
        "Mod4+h" = "split h";
        "Mod4+v" = "split v";

        # Полноэкранный режим
        "Mod4+space" = "fullscreen toggle";

        # Макет
        "Mod4+Shift+s" = "layout stacking";
        "Mod4+Shift+t" = "layout tabbed";
        "Mod4+a" = "layout toggle split";

        # Плавающий режим
        "Mod4+Shift+space" = "floating toggle";
        "Mod4+f" = "focus mode_toggle";

        # Переключение рабочих пространств
        "Mod4+Shift+Right" = "workspace next";
        "Mod4+Shift+Left" = "workspace prev";
        "Alt+Tab" = "focus next";

        # Перемещение рабочих пространств между мониторами
        "Mod4+Control+Right" = "move workspace to output right";
        "Mod4+Control+Left" = "move workspace to output left";

        # Переключение на рабочие пространства 1-10
        "Mod4+1" = "workspace \"${ws1}\"";
        "Mod4+2" = "workspace \"${ws2}\"";
        "Mod4+3" = "workspace \"${ws3}\"";
        "Mod4+4" = "workspace \"${ws4}\"";
        "Mod4+5" = "workspace \"${ws5}\"";
        "Mod4+6" = "workspace \"${ws6}\"";
        "Mod4+7" = "workspace \"${ws7}\"";
        "Mod4+8" = "workspace \"${ws8}\"";
        "Mod4+9" = "workspace \"${ws9}\"";
        "Mod4+0" = "workspace \"${ws0}\"";

        # Перемещение контейнеров на рабочие пространства
        "Mod4+Shift+1" = "move container to workspace \"${ws1}\"";
        "Mod4+Shift+2" = "move container to workspace \"${ws2}\"";
        "Mod4+Shift+3" = "move container to workspace \"${ws3}\"";
        "Mod4+Shift+4" = "move container to workspace \"${ws4}\"";
        "Mod4+Shift+5" = "move container to workspace \"${ws5}\"";
        "Mod4+Shift+6" = "move container to workspace \"${ws6}\"";
        "Mod4+Shift+7" = "move container to workspace \"${ws7}\"";
        "Mod4+Shift+8" = "move container to workspace \"${ws8}\"";
        "Mod4+Shift+9" = "move container to workspace \"${ws9}\"";
        "Mod4+Shift+0" = "move container to workspace \"${ws0}\"";

        # Выход
        "Mod4+Shift+q" =
          "exec i3-nagbar -t warning -m 'You pressed the exit shortcut. Do you really want to exit i3? This will end your X session.' -b 'Yes, exit i3' 'i3-msg exit'";

        # Режим изменения размера
        "Mod4+r" = "mode \"resize\"";
        "Mod4+s" = "exec shutter -f";
        "Mod4+z" = "split toggle";

        # Скрыть текущее окно в scratchpad
        "Mod4+minus" = "move scratchpad";
        "Mod4+plus" = "scratchpad show";
      };

      # ── Режимы ──────────────────────────────────────────────────────────
      modes = {
        resize = {
          Left = "resize shrink width 1 px or 1 ppt";
          Down = "resize grow height 1 px or 1 ppt";
          Up = "resize shrink height 1 px or 1 ppt";
          Right = "resize grow width 1 px or 1 ppt";
          Return = "mode default";
          Escape = "mode default";
        };
      };

      # ── Автозапуск ──────────────────────────────────────────────────────
      startup = [
        {
          command = "compton -i0.9";
          always = false;
        }
        {
          command = "${pkgs.feh}/bin/feh --bg-center -. ${../configs/i3/nixos-wp2.png}";
          always = false;
        }
        {
          command = "nm-applet";
          always = false;
        }
        {
          command = "blueman-applet";
          always = false;
        }
        {
          command = "autotiling --splitratio 1.61";
          always = true;
        }
        {
          command = "emacs --daemon";
          always = false;
        }
        {
          command = "xrandr --output ${primary} --primary";
          always = false;
        }
        {
          command = "xrandr --output ${nonprimary} --left-of ${primary}";
          always = false;
        }
      ]
      ++ (
        if isLaptop then
          [
            {
              command = "xfce4-power-manager";
              always = false;
            }
          ]
        else
          [ ]
      );
    };
    # ── Дополнительные команды, не выражаемые через структурированную конфигурацию ──
    extraConfig = ''
      popup_during_fullscreen smart
    '';
  };

  programs = {
    feh = {
      enable = true;
    };

    rofi = {
      enable = true;
      # theme = "${pkgs.rofi}/share/rofi/themes/transparent.rasi";
    };

    i3blocks = {
      enable = true;
      bars = {
        top-nonprim = {
          title = {
            align = "center";
            min_width = 0;
            command = "xtitle";
            interval = 1;
            font = "monospace-13";
            color = "#ff8844";
            separator = true;
            separator_block = 15;
          };

          time = lib.hm.dag.entryAfter [ "title" ] {
            min_width = 50;
            align = "center";
            command = "echo \"$(date +'%H:%M')\"";
            interval = 1;
            color = "#33aa44";
            separator = false;
          };
        };

        top = {
          title = {
            align = "center";
            min_width = 0;
            command = "xtitle";
            interval = 1;
            font = "monospace-13";
            color = "#ff8844";
            separator = false;
            separator_block = 15;
          };

          date = lib.hm.dag.entryAfter [ "title" ] {
            min_width = 100;
            align = "center";
            command = "echo \"$(date +'%a %d %b')\"";
            interval = 1;
            color = "#5566aa";
            separator = false;
          };

          time = lib.hm.dag.entryAfter [ "date" ] {
            min_width = 50;
            align = "center";
            command = "echo \"$(date +'%H:%M')\"";
            interval = 1;
            color = "#33aa44";
            separator = false;
          };

          battery = lib.hm.dag.entryAfter [ "time" ] (
            if isLaptop then
              {
                min_width = 50;
                align = "left";
                command = "echo \"$(acpi -b | grep -E -o '[0-9][0-9]?[0-9]?%')\"";
                label = "⚡";
                interval = 30;
                separator = false;
              }
            else
              { }
          );

          ram = lib.hm.dag.entryAfter [ "battery" ] {
            min_width = 70;
            align = "center";
            command = "echo \"$(free | awk '/^Mem:/ {printf \"M: %.1f%%\", $3/$2 * 100.0}')\"";
            interval = 5;
            color = "#ff8844";
          };
        };
      };
    };
  };

  services.screen-locker = {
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
  };
}
