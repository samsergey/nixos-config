/etc/nixos/
├── flake.nix                    # Определяет два хоста: laptop и minipc
├── common/
│   ├── default.nix              # Общая системная конфигурация (сеть, пользователи, TLP и т.д.)
│   └── syncthing.nix            # Конфигурация Syncthing (общая для обоих)
├── 50          # Импортирует common + свой hardware
│   │   └── hardware-configuration.nix
│   └── minipc/
│       ├── default.nix
│       └── hardware-configuration.nix
├── modules/
│   ├── emacs.nix                # Ваши существующие модули
│   └── latex.nix
└── home/
    └── sergey.nix               # Общая конфигурация Home Manager
