{ pkgs, inputs, ... }:

{
  imports = [ inputs.stylix.nixosModules.stylix ];
  
  stylix = {
    enable = true;
    
    # Цветовая схема: используйте встроенную base16-schemes или укажите собственный файл
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";

    # base16-espresso
    
    # Шрифты: monospace с Nerd Fonts (для иконок i3bar/терминала)
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "Source Code Pro";
      };
      sansSerif = {
        package = pkgs.dejavu_fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.dejavu_fonts;
        name = "Source Serif Pro";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      
      sizes = {
        applications = 16;
        terminal = 12;
        desktop = 12;
        popups = 12;
      };
    };
    
    # Обои: при указании изображения Stylix автоматически сгенерирует цветовую схему
    # image = ./assets/wallpaper.jpg;
    
    # Прозрачность
    opacity = {
      applications = 0.9;
      terminal = 0.9;
      popups = 0.9;
    };
  };
}
