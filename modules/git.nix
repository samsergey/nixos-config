{ pkgs, ... }:

{
  # В Home Manager пакеты устанавливаются через home.packages
  home.packages = with pkgs; [
    # gh
  ];

  programs.git = {
    enable = true;

    # В Home Manager используется settings, а не config
    settings = {
      user = {
        name = "Sergey Samoylenko";
        email = "samsergey@yandex.ru";
      };

      http = {
        version = "HTTP/1.1";
      };

      url."git@github.com:".insteadOf = [
        "https://github.com/"
        "https://gist.github.com/"
      ];
    };

    lfs.enable = true;
  };
}
