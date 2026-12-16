{ pkgs, ... }:

{
  # В Home Manager пакеты устанавливаются через home.packages
  home.packages = with pkgs; [
    gh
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

      credential."https://github.com".helper = [
        ""
        "!/home/sergey/.nix-profile/bin/gh auth git-credential"
      ];

      credential."https://gist.github.com".helper = [
        ""
        "!/home/sergey/.nix-profile/bin/gh auth git-credential"
      ];
    };

    lfs.enable = true;
  };
}
