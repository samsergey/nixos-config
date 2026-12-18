{ pkgs, ... }:

pkgs.emacsPackages.trivialBuild {
  pname = "elegant-emacs";
  version = "0.1.0"; # укажите версию или дату

  # Путь к директории с исходниками (относительно файла деривации)
  src = ./elegant-emacs;

  # Если пакет требует другие Emacs-пакеты, перечислите их здесь:
  # packageRequires = with pkgs.emacsPackages; [ dash s ];
}
