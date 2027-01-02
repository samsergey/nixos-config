{ pkgs, inputs, ... }:

{
  imports = [ inputs.stylix.nixosModules.stylix ];
  
  stylix = {
    enable = true;
    
    # Цветовая схема: используйте встроенную base16-schemes или укажите собственный файл
    base16Scheme = "${pkgs.base16-schemes}/share/themes/tomorrow-night.yaml";

    # base16-espresso
    # base16-tomorrow-night
    
    # Шрифты: monospace с Nerd Fonts (для иконок i3bar/терминала)
    fonts = {
      monospace = {
        name = "Source Code Pro";
      };
      sansSerif = {
        name = "Noto Sans";
      };
      serif = {
        name = "Source Serif Pro";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      
      sizes = {
        applications = 13;
        terminal = 12;
        desktop = 14;
        popups = 12;
      };
    };

    icons = {
      enable = true;
      package = pkgs.adwaita-icon-theme;
      dark = "Numix";
      light = "Numix";
    };

    cursor = {
      name = "Bibata-Modern-Ice";
      size = 24;
      package = pkgs.bibata-cursors;
    };
    
    # Обои: при указании изображения Stylix автоматически сгенерирует цветовую схему
    # image = ../../home/configs/i3/nixos-wp2.png;
    
    # Прозрачность
    # opacity = {
    #   applications = 0.9;
    #   terminal = 0.9;
    #   popups = 0.9;
    # };
  };
}
