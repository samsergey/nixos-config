{ ... }:

{
  programs.i3blocks = {
    enable = true;

    bars = {
      # Имя бара произвольно, оно определяет имя файла в ~/.config/i3blocks/
      main = {
        # Глобальные настройки (соответствуют верхнему уровню вашего исходного файла)
        markup = "pango";
        full_text = "";
        align = "center";
        color = "#bada55";
        separator = false;
        separator_block_width = 5;

        title = {
          align = "left";
          command = "xtitle";
          interval = 1;
          color = "#ff8844";
        };
        р
          separator = { };

        date = {
          command = "echo \"$(date +'%a %d %b')\"";
          interval = 1;
          color = "#5566aa";
        };

        separator = { };
        
        time = {
          command = "echo \"$(date +'%H:%M')\"";
          interval = 1;
          color = "#33aa44";
        };

        separator = { };
        
        battery = {
          command = "echo \"$(acpi -b | grep -E -o '[0-9][0-9]?[0-9]?%')\"";
          label = "⚡";
          interval = 30;
        };
      };
    };
  };
}
