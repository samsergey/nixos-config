# ============================================================================
# modules/emacs.nix — сборка Emacs с пакетами для разных пользователей
# ============================================================================
# Возвращает набор из двух сборок Emacs:
#   - system: базовая сборка для systemPackages (root и все пользователи).
#             Содержит только общие пакеты (commonPackages).
#   - user:   сборка для пользователя sergey (Home Manager).
#             Содержит общие пакеты + пользовательские (программирование,
#             LaTeX, Haskell, Julia и т.д.).
#
# Разделение позволяет root иметь минимальный Emacs, а sergey — с полным
# набором пакетов, не дублируя общие пакеты в двух местах.
#
# Используется:
#   - common/default.nix: emacsBuild.system → environment.systemPackages
#   - home/sergey.nix:    emacsBuild.user   → programs.emacs.package
# ============================================================================

{ pkgs, ... }:

let
  # Базовый пакет Emacs (без пакетов расширений).
  # pkgs.emacs — стабильная версия (Lucid). При необходимости можно заменить
  # на pkgs.emacs-gtk (GTK) или pkgs.emacs-pgtk (Wayland).
  emacsBase = pkgs.emacs;

  # Набор пакетов для выбранной версии Emacs.
  # emacsPackagesFor возвращает набор, привязанный к конкретной версии Emacs.
  emacsPackages = pkgs.emacsPackagesFor emacsBase;
  
  # ── Общие пакеты (для system и user) ──────────────────────────────────────
  # Эти пакеты нужны и root, и sergey. Определены здесь, чтобы не дублировать
  # их в двух сборках.
  commonPackages = epkgs: with epkgs; [
    use-package          # Декларативная конфигурация пакетов
    multiple-cursors     # Несколько курсоров одновременно
    super-save           # Автосохранение при потере фокуса
    yaml-mode            # Режим для YAML
    nix-mode             # Режим для Nix
    markdown-mode        # Режим для Markdown
    edwina              # Управление окнами (стековая раскладка)
  ];
  
  elegant-emacs = pkgs.callPackage ../../home/pkgs/elegant-emacs {};

  proofread = pkgs.callPackage ../../home/pkgs/proofread {
    inherit emacsPackages;
  };

  # ── Функция сборки Emacs с пакетами ───────────────────────────────────────
  # Принимает функцию extraPackages, которая получает набор epkgs и возвращает
  # список дополнительных пакетов. Общие пакеты добавляются автоматически.
  mkEmacs = extraPackages:
    emacsPackages.emacsWithPackages (epkgs:
      commonPackages epkgs
      ++ extraPackages epkgs
    );
in
{
  # ── Emacs для systemPackages и root ───────────────────────────────────────
  # Базовая сборка: только общие пакеты (commonPackages).
  # Доступна root и всем пользователям через environment.systemPackages.
  system = mkEmacs (_: [ ]);

  # ── Emacs для пользователя sergey ─────────────────────────────────────────
  # Полная сборка: общие пакеты + пакеты для программирования, LaTeX, Haskell,
  # Julia и т.д. Доступна только sergey через Home Manager (programs.emacs).
  user = mkEmacs (epkgs: with epkgs; [
    # ── LaTeX ──
    auctex               # Режим для LaTeX

    # ── Редактирование и навигация ──
    beacon               # Визуальный маркер при перемещении курсора
    company              # Автодополнение
    company-fuzzy        # Нечёткое автодополнение для company
    darkroom             # Режим «без отвлечений» для письма
    flx                  # Нечёткое сопоставление (для company)
    flyspell-correct-popup  # Исправление орфографии через всплывающее меню
    flycheck
    flycheck-languagetool
    hl-todo              # Подсветка TODO/FIXME
    move-text            # Перемещение строк/регионов
    nerd-icons           # Иконки (Nerd Fonts)
    nerd-icons-dired     # Иконки в dired
    which-key            # Подсказки по горячим клавишам

    # ── Haskell ──
    haskell-mode         # Режим для Haskell
    hindent              # Форматирование Haskell
    lsp-haskell          # LSP для Haskell
    lsp-mode             # LSP-клиент
    lsp-ui               # UI для LSP

    # ── Julia ──
    julia-mode           # Режим для Julia
    julia-repl           # REPL для Julia

    # ── Документы ──
    pandoc-mode          # Режим для Pandoc

    # ── Тема и оформление ──
    elegant-emacs

    # ── LLM ──
    gptel
    proofread
  ]);

  services.languagetool = {
      enable = true;
      port = 8081;
      public = false;
    };
}
