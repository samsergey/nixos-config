{ pkgs, ... }:

let
  emacsBase = pkgs.emacs;

  emacsPackages = pkgs.emacsPackagesFor emacsBase;

  commonPackages = epkgs: with epkgs; [
    use-package
    multiple-cursors
    super-save
    yaml-mode
    nix-mode
    markdown-mode
    edwina
  ];

  mkEmacs = extraPackages:
    emacsPackages.emacsWithPackages (epkgs:
      commonPackages epkgs
      ++ extraPackages epkgs
    );

in
{
  # Emacs для systemPackages и root: общий набор.
  system = mkEmacs (_: [ ]);

  # Добавьте сюда пакеты обычного пользователя.
  user = mkEmacs (epkgs: with epkgs; [
    auctex
    beacon
    company
    company-fuzzy
    darkroom
    flx
    flyspell-correct-popup
    haskell-mode
    haskell-mode
    hindent
    hl-todo
    julia-mode
    julia-repl
    lsp-haskell
    lsp-haskell
    lsp-mode
    lsp-ui
    move-text
    nerd-icons
    nerd-icons-dired
    pandoc-mode
    pandoc-mode
    which-key
  ]);
}
