{ pkgs, ... }:

{
  xsession.windowManager.i3 = {
    enable = true;
    config = {
      bars = [
        {
          position = "top";
          statusCommand = "${pkgs.i3blocks}/bin/i3blocks -c ~/.config/i3blocks/conf";
          # или используйте i3status:
          # statusCommand = "${pkgs.i3status}/bin/i3status -c ~/.config/i3status/config";
        }
      ];
    };
  };
  
  programs.i3blocks = {
    enable = true;

    bars = {
      conf = {
        # Имя бара произвольно, оно определяет имя файла в ~/.config/i3blocks/
        main = {
          # Глобальные настройки (соответствуют верхнему уровню вашего исходного файла)
          markup = "pango";
          full_text = "";
          align = "left";
          color = "#bada55";
          separator_block_width = 5;
        };
        
        title = {
          min_width = 100;
          align = "center";
          command = "xtitle";
          interval = 1;
          color = "#ff8844";
        };
        
        separator = { };
        
        date = {
          command = "echo \"$(date +'%a %d %b')\"";
          interval = 1;
          color = "#5566aa";
        };
        
        time = {
          command = "echo \"$(date +'%H:%M')\"";
          interval = 1;
          color = "#33aa44";
        };
        
        battery = {
          command = "echo \"$(acpi -b | grep -E -o '[0-9][0-9]?[0-9]?%')\"";
          label = "⚡";
          interval = 30;
        };
      };
    };
  };

  programs.i3status = {
    enable = true;

    general = {
      output_format = "i3bar";
      separator = " ";
      colors = true;
      interval = 1;
    };

    modules = {
      "wireless wlan0" = {
        position = 1;
        settings = {
          format_up = "W: (%quality at %essid) %ip";
          format_down = "W: down";
        };
      };

      "time" = {
        position = 2;
        settings = {
          format = "  %d.%m.%y  %H:%M";
        };
      };

      "volume master" = {
        position = 1;
        settings = {
          device = "pulse:1";
          format = "♪ %volume";
          format_muted = "♪ muted (%volume)";
        };
      };
    };
  };
}

