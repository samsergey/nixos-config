# ============================================================================
# flake.nix — точка входа для мультихост-конфигурации NixOS
# ============================================================================
# Flake определяет:
#   - inputs  — внешние зависимости (nixpkgs, home-manager), фиксируемые в flake.lock
#   - outputs — то, что предоставляется: здесь nixosConfigurations для каждого хоста
#
# ВАЖНО: flake видит только файлы, отслеживаемые Git.
#
# Архитектура (system) больше не задаётся здесь — она объявляется в каждом
# хосте через `nixpkgs.hostPlatform` в hosts/<name>/default.nix.
# Это позволяет добавлять хосты с разными архитектурами (x86_64-linux, aarch64-linux).
# ============================================================================

{
  # ── Входы (зависимости) ──────────────────────────────────────────────────
  #
  # ОБНОВЛЕНИЕ ВЕРСИЙ (вместо nix-channel / nixos-rebuild --upgrade):
  #
  #   Flake НЕ использует каналы nix-channel. Команда `nixos-rebuild --upgrade`
  #   с flake не работает. Вместо неё:
  #
  #   1. Обновить зависимости до последних коммитов в указанных ветках:
  #        nix flake update
  #      (перезаписывает flake.lock; после этого обязательно закоммитить flake.lock)
  #
  #   2. Пересобрать систему:
  #        sudo nixos-rebuild switch --flake .#tuxedo
  #
  #   ПЕРЕХОД НА НОВУЮ ВЕТКУ NixOS:
  #   1. Изменить версию в nixpkgs.url и home-manager.url
  #      (например, "26.05" → "26.11")
  #   2. Выполнить `nix flake update`
  #   3. Пересобрать систему
  #   4. Закоммитить flake.nix и flake.lock
  #
  #   ВАЖНО: ветки nixpkgs и home-manager должны соответствовать друг другу.
  #   Несовпадение (например, nixpkgs 26.05 + home-manager master/27.05)
  #   приводит к тому, что useUserPackages не создаёт профиль пользователя
  #   и пакеты Home Manager не попадают в $PATH.
  # ─────────────────────────────────────────────────────────────────────────

  inputs = {
    # Ветка Nixpkgs, соответствующая указанной версии NixOS.
    # Конкретный коммит фиксируется в flake.lock при первом `nix flake update`.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      # Home Manager привязан к ветке release-XX.YY, синхронизированной с NixOS.
      # Та же nixosVersion, что и у nixpkgs — это гарантирует совместимость.
      url = "github:nix-community/home-manager/release-26.11";

      # Home Manager должен использовать тот же Nixpkgs, что и корневой flake.
      # Без follows он тянул бы свою копию Nixpkgs → дублирование пакетов и конфликты версий.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    happ-nix = {
      url = "github:d4hl/happ-nix/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    happ-cli = {
      url = "github:Tr0sT/happ-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # stylix = {
    #   url = "github:nix-community/stylix/release-26.11";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  # ── Выходы (конфигурации хостов) ─────────────────────────────────────────
  # `@inputs` позволяет передавать все входы в модули через specialArgs.
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      # ── Общие модули для всех хостов ──────────────────────────────────────
      # Сюда выносится всё, что одинаково для ноутбука и мини-ПК.
      # hardware-configuration.nix сюда НЕ входит — он уникален для каждой машины.
      commonModules = [
        # Общая системная конфигурация: сеть, пользователи, TLP, X11/i3, шрифты и т.д.
        ./common/default.nix

        # Syncthing — пока закомментирован, будет включён при настройке синхронизации.
        #./common/syncthing.nix

        # Подключение Home Manager как модуля NixOS.
        # Это позволяет применять Home Manager в составе `nixos-rebuild switch`,
        # а не отдельной командой `home-manager switch`.
        home-manager.nixosModules.home-manager

        # Настройки Home Manager на уровне NixOS.
        {
          # Пакеты Home Manager используют глобальный Nixpkgs (из flake),
          # а не собственную копию. Это гарантирует согласованность версий.
          home-manager.useGlobalPkgs = true;

          # Пакеты Home Manager устанавливаются в /etc/profiles/per-user/<user>/bin,
          # а не в ~/.nix-profile. Это позволяет им быть в $PATH без ручных настроек.
          # ВАЖНО: если /etc/profiles/per-user/sergey уже существует как реальный каталог
          # (а не симлинк), NixOS не сможет создать симлинк и выдаст предупреждение.
          # Решение: `sudo rm -rf /etc/profiles/per-user/sergey` перед пересборкой.
          home-manager.useUserPackages = true;

          # Пользовательская конфигурация Home Manager.
          # home/sergey.nix — это модуль (функция { pkgs, ... }: { ... }),
          # который Home Manager вызывает с нужными аргументами.
          home-manager.users.sergey = import ./home/sergey.nix;
        }
      ];
    in
    {
      # ── Определения хостов ────────────────────────────────────────────────
      nixosConfigurations = {
        # Ноутбук TUXEDO.
        # Архитектура задаётся внутри hosts/tuxedo/default.nix через nixpkgs.hostPlatform.
        tuxedo = nixpkgs.lib.nixosSystem {
          # specialArgs передаёт inputs (nixpkgs, home-manager и т.д.) в модули,
          # чтобы они могли ссылаться на них, например, для дополнительных flake-входов.
          specialArgs = { inherit inputs; };

          # Общие модули + хост-специфичный модуль (hardware-configuration.nix,
          # hostName, resumeDevice, сетевые профили, сетевой диск, nixpkgs.hostPlatform).
          modules = commonModules ++ [ ./hosts/tuxedo/default.nix ];
        };

        # Мини-ПК — пока закомментирован, будет добавлен при настройке второй машины.
        # Структура аналогична tuxedo: общие модули + hosts/minipc/default.nix
        # (с собственным hardware-configuration.nix и nixpkgs.hostPlatform).
        minipc = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = commonModules ++ [ ./hosts/minipc/default.nix ];
        };
      };
    };
}
