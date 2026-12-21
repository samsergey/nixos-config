{ ... }:

{
  programs.i3blocks = {
    enable = true;

    bars = {
      top = {
        # Имя бара произвольно, оно определяет имя файла в ~/.config/i3blocks/
        main = {
          # Глобальные настройки (соответствуют верхнему уровню вашего исходного файла)
          markup = "pango";
          full_text = "";
          align = "left";
          color = "#696969"; #"#bada55";
          separator_block_width = 5;
        };
        
        title = {
          min_width = 100;
          align = "center";
          command = "xtitle";
          interval = 1;
          color =  "#696969"; # "#ff8844";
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
}

