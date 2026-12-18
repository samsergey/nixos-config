# NixOS Configuration

Конфигурация NixOS для двух машин (ноутбук и мини-ПК) с использованием Flakes и Home Manager.

## Структура директории

```
~/nixos-config/
├── flake.nix # Входы: nixpkgs 26.05, home-manager release-26.05
├── flake.lock # Зафиксированные ревизии зависимостей
├── README.md # Документация структуры и workflow
│
├── common/
│ └── default.nix # Общая системная конфигурация (сеть, X11/i3, TLP, пакеты)
│
├── hosts/
│ └── tuxedo/
│ ├── default.nix # Ноутбучное: hostName, timeZone, resume, крышка, тачпад, TLP, сеть
│ └── hardware-configuration.nix # Сгенерирован на tuxedo (не шарится)
│
├── home/
│ ├── sergey.nix # Конфигурация Home Manager для sergey
│ ├── configs/ # Конфигурационные файлы (симлинки через home.file)
│ │ ├── emacs/init.el
│ │ ├── fish/
│ │ ├── haskell/
│ │ ├── i3/
│ │ ├── i3blocks/
│ │ ├── i3status/
│ │ └── lxterminal/
│ ├── modules/ # Модули Home Manager
│ │ ├── git.nix # Git: SSH, insteadOf, LFS
│ │ ├── haskell.nix # Haskell: ghc, cabal, stack, HLS, hlint, hpack
│ │ ├── latex.nix # TeX Live + printcolormanager + шрифты
│ │ ├── mime.nix # MIME-ассоциации
│ │ └── i3/
│ │ ├── i3-battery-popup/ # Пакет: предупреждение о разряде батареи
│ │ └── monitor-scripts/ # Пакет: скрипты для 1/2 мониторов
│ └── pkgs/
│ └── printcolormanager.nix # Кастомный TeX-пакет (outputs = [ "tex" ], preHook)
│
├── modules/
│ ├── emacs.nix # Сборки Emacs: system (root) и user (sergey)
│ └── emacs/site-start.el # Глобальные настройки Emacs для root
│
└── pkgs/
├── elegant-emacs.nix # Деривация локального Emacs-пакета
├── elegant-emacs/ # Исходники elegant-emacs (LICENSE, README, .el, data/)
└── flclashx/
├── flclashx.nix # Деривация FlClashX из .deb
├── FlClashX-linux-amd64.deb # Исходный .deb
└── FlClashX-linux-amd64.AppImage
```

### Ключевые принципы

- **`hardware-configuration.nix`** уникален для каждой машины и **никогда не шарится**.
- **`common/default.nix`** содержит всё, что одинаково для обеих машин.
- **`hosts/<name>/default.nix`** содержит только хост-специфичные настройки (hostName, сетевые профили, resume).
- **`home/sergey.nix`** — единая конфигурация Home Manager для пользователя.
- **Flake видит только файлы, отслеживаемые Git**. Перед каждой сборкой выполняйте `git add -A`.

## Workflow

### Ежедневная работа

```bash
cd ~/nixos-config

# 1. Получить изменения (если работали на другой машине)
git pull

# 2. Внести правки в .nix файлы

# 3. Добавить новые/изменённые файлы (ОБЯЗАТЕЛЬНО перед сборкой!)
git add -A

# 4. Собрать систему
sudo nixos-rebuild switch --flake .#tuxedo   # или .#minipc

# 5. Зафиксировать изменения
git commit -m "Описание изменений"
git push
```

### 1. Обновление пакетов текущей системы

Обновление зависимостей (nixpkgs, home-manager) до последних коммитов в указанных ветках:

```bash
cd ~/nixos-config

# Обновить все inputs (nixpkgs, home-manager) и перезаписать flake.lock
nix flake update

# Пересобрать систему с обновлёнными пакетами
sudo nixos-rebuild switch --flake .#laptop

# Зафиксировать обновление
git add flake.lock
git commit -m "Update flake inputs"
git push
```

> **Важно:** `nixos-rebuild switch --upgrade` с flake **не работает**. Вместо него используется `nix flake update`.

### 2. Переключение на новую версию NixOS

При переходе на новую ветку (например, с `nixos-26.05` на `nixos-26.11`):

```bash
cd ~/nixos-config

# 1. Изменить ветку nixpkgs в flake.nix
#    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
#    home-manager.url = "github:nix-community/home-manager/release-26.11";

# 2. Обновить lock-файл
nix flake update

# 3. Пересобрать систему
sudo nixos-rebuild switch --flake .#laptop

# 4. Проверить, что всё работает, затем зафиксировать
git add flake.nix flake.lock
git commit -m "Upgrade to NixOS 26.11"
git push
```

> **Совет:** перед обновлением создайте именованное поколение для защиты отката:
> ```bash
> sudo nix-env -p /nix/var/nix/profiles/system-stable --set /nix/var/nix/profiles/system
> ```

### 3. Синхронизация настроек между двумя машинами

**Через Git (основной способ):**

```bash
# На машине, где внесены изменения:
cd ~/nixos-config
git add -A
git commit -m "Description"
git push

# На другой машине:
cd ~/nixos-config
git pull
sudo nixos-rebuild switch --flake .#minipc
```

**Через Syncthing (для файлов, не входящих в Git):**

Syncthing синхронизирует папку `/home/sergey/Sync` между машинами. Используйте её для документов, заметок и других данных, которые не должны попадать в Git.

**Первоначальная настройка мини-ПК:**

```bash
# На мини-ПК:
git clone git@github.com:ВАШ_ЛОГИН/nixos-config.git ~/nixos-config
cd ~/nixos-config

# Сгенерировать hardware-configuration.nix для мини-ПК
sudo nixos-generate-config --show-hardware-config > hosts/minipc/hardware-configuration.nix

# Добавить файл в Git
git add hosts/minipc/hardware-configuration.nix
git commit -m "Add minipc hardware config"
git push

# Собрать систему
sudo nixos-rebuild switch --flake .#minipc
```

## Полезные команды

### Управление поколениями

```bash
# Список поколений
sudo nix-env --list-generations -p /nix/var/nix/profiles/system

# Удалить ненужные поколения (замените номера)
sudo nix-env --delete-generations -p /nix/var/nix/profiles/system 12 13 14

# Защитить текущее поколение от сборщика мусора
sudo nix-env -p /nix/var/nix/profiles/system-stable --set /nix/var/nix/profiles/system

# Очистка хранилища
sudo nix-collect-garbage -d
```

### Проверка конфигурации

```bash
# Проверить, что flake собирается без ошибок
nix flake check

# Посмотреть, какие пакеты будут установлены
nix eval .#nixosConfigurations.laptop.config.environment.systemPackages --apply 'map (p: p.name)'
```

### SSH-агент в fish

```fish
# Запустить ssh-agent
ssh-agent -c | source

# Добавить ключ
ssh-add ~/.ssh/id_ed25519
```

## Требования

- NixOS 26.05 или новее
- Git
- Home Manager (подключён через flake)
- SSH-ключ для доступа к GitHub (или Personal Access Token для HTTPS)
