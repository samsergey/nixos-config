# Настройки графмческой системы и оконных менеджеров
{ pkgs, ... }:

{
  services = {
    # Display Manager: автологин в i3 без экрана входа.
    displayManager = {
      defaultSession = "none+i3";
      autoLogin = {
        enable = true;
        user = "sergey";
      };
    };

    xserver = {
      enable = true;
      autorun = true;
      windowManager.i3.enable = true;
      displayManager.lightdm.enable = true;

      # Раскладка: переключение Caps Lock, индикатор Caps Lock.
      xkb = {
        model = "Microsoft";
        options = "grp:caps_toggle,grp_led:caps";
        layout = "us,ru";
      };

      # Таймаут xautolock (10000 секунд ≈ 2.8 часа).
      xautolock.time = 10000;
    };

    # Виртуальная файловая система GNOME (для pcmanfm и других GTK-приложений).
    gvfs.enable = true;
  };

  # ── Шрифты (системные, доступны root и всем пользователям) ────────────────
  fonts = {
    packages = with pkgs; [
      source-code-pro
      source-sans-pro
      source-serif-pro
    ];
    fontconfig = {
      defaultFonts = {
        serif = [
          "Source Serif Pro"
          "DejaVu Serif"
        ];
        sansSerif = [
          "Noto Sans"
          "DejaVu Sans"
        ];
        monospace = [ "Source Code Pro" ];
      };
    };
  };

  environment = {
    systemPackages = with pkgs; [
      xfce4-panel
      xfce4-settings
      xfwm4-themes
    ];
  };
}
