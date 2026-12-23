{ pkgs, emacsPackages }:

let
  emacsPackages = pkgs.emacsPackages;
in
emacsPackages.buildEmacsPackage {
  pname = "my-emacs";
  version = "0.1.0";

  src = ./src;

  packageRequires = with emacsPackages; [
    use-package          # Декларативная конфигурация пакетов
    multiple-cursors     # Несколько курсоров одновременно
    super-save           # Автосохранение при потере фокуса
    yaml-mode            # Режим для YAML
    nix-mode             # Режим для Nix
    markdown-mode        # Режим для Markdown
    edwina              # Управление окнами (стековая раскладка)
  ];
}
