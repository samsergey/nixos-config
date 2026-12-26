# ============================================================================
# modules/haskell.nix — пакеты и конфигурация Haskell для пользователя sergey
# ============================================================================
# Импортируется в home/sergey.nix.
# Устанавливает инструменты Haskell в пользовательский профиль (home.packages)
# и размещает конфигурационные файлы Stack и Cabal.
#
# В Home Manager нет встроенных опций programs.stack / programs.cabal,
# поэтому конфигурация управляется через home.file (симлинки на файлы
# в репозитории).
#
# ВАЖНО: файлы ./haskell/config.yaml и ./haskell/config должны существовать
# и быть отслеживаемы Git (git add -A), иначе Home Manager не создаст симлинки.
# ============================================================================

{ pkgs, ... }:

{
  home = {
    # ── Пакеты Haskell ──────────────────────────────────────────────────────
    # Устанавливаются в профиль пользователя sergey (не видны root и другим).
    packages = with pkgs; [
      cabal-install                        # Система сборки и менеджер пакетов
      ghc                                  # Компилятор Glasgow Haskell Compiler
      haskellPackages.ghc-lib-parser       # Парсер GHC как библиотека
      haskellPackages.haskell-language-server  # LSP-сервер для Haskell
      haskellPackages.zlib                 # Haskell-привязки к zlib
      hlint                                # Линтер для Haskell
      hpack                                # Генерация .cabal из package.yaml
      stack                                # Сборка проектов и управление зависимостями

      # Системные библиотеки (OpenGL, сжатие)
      freeglut
      libGL
      libGLU
      mesa
      zlib
      zlib.dev
    ];

    # ── Конфигурационные файлы ──────────────────────────────────────────────
    # home.file создаёт симлинки из ~/.stack/config.yaml и ~/.cabal/config
    # на файлы в репозитории modules/haskell/.
    #
    # Stack: ~/.stack/config.yaml — глобальная конфигурация (templates, allow-newer и т.д.)
    # Cabal: ~/.cabal/config — конфигурация репозиториев и параметров сборки
    file = {
      ".stack/config.yaml".source = ../configs/haskell/config.yaml;
      ".cabal/config".source = ../configs/haskell/config;
    };
  };
}
