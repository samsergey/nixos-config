# Конфигурация NixOS

Персональная конфигурация NixOS с использованием Nix Flakes и интегрированного Home Manager.

Основная машина — ноутбук `tuxedo`. Система используется для научного программирования, подготовки публикаций, работы с документами и локальными языковыми моделями.

Основная среда разработки — GNU Emacs.

## Содержание

- [Состав системы](#состав-системы)
- [Структура репозитория](#структура-репозитория)
- [Повседневная работа](#повседневная-работа)
- [Обновление зависимостей](#обновление-зависимостей)
- [Локальная языковая модель](#локальная-языковая-модель)
- [Резервное копирование](#резервное-копирование)
- [Диагностика и откат](#диагностика-и-откат)
- [Внешние данные и секреты](#внешние-данные-и-секреты)

## Состав системы

| Компонент | Значение |
|---|---|
| Хост | `tuxedo` |
| Пользователь | `sergey` |
| Архитектура | `x86_64-linux` |
| Конфигурация | Nix Flakes |
| Пользовательское окружение | Home Manager как модуль NixOS |
| Графическая среда | X11 и i3 |
| Оболочка | Fish |
| Редактор | GNU Emacs |
| Основная технология вёрстки | LuaLaTeX |
| Локальная модель | Qwen3.5 через `llama.cpp` |

Единственная активная цель сборки, описанная в этом README, —
`nixosConfigurations.tuxedo`.

Home Manager применяется при общей пересборке NixOS. Отдельный
запуск `home-manager switch` для обычной работы не требуется.

## Структура репозитория

```text
.
├── .gitignore
├── AGENTS.md
├── README.md
├── common
│   ├── configs
│   │   └── emacs
│   │       └── site-start.el
│   ├── default.nix
│   ├── modules
│   │   └── emacs.nix
│   └── pkgs
│       └── flclashx
│           ├── FlClashX-linux-amd64.AppImage
│           ├── FlClashX-linux-amd64.deb
│           └── flclashx.nix
├── flake.lock
├── flake.nix
├── home
│   ├── configs
│   │   ├── emacs
│   │   │   └── init.el
│   │   ├── haskell
│   │   │   ├── config
│   │   │   └── config.yaml
│   │   ├── lxterminal
│   │   │   └── lxterminal.conf
│   │   └── qView
│   │       └── qView.conf
│   ├── modules
│   │   ├── fish.nix
│   │   ├── git.nix
│   │   ├── haskell.nix
│   │   ├── i3
│   │   │   ├── i3.nix
│   │   │   └── nixos-wp2.png
│   │   ├── latex.nix
│   │   └── mime.nix
│   ├── pkgs
│   │   ├── elegant-emacs
│   │   │   └── default.nix
│   │   ├── monitor-scripts
│   │   │   ├── default.nix
│   │   │   ├── onemonitor.sh
│   │   │   └── twomonitors.sh
│   │   ├── preprint
│   │   │   ├── README.md
│   │   │   ├── batch_preprint.sh
│   │   │   ├── default.nix
│   │   │   ├── icc/
│   │   │   ├── preprint.sh
│   │   │   ├── preprint_all.sh
│   │   │   ├── rgb2cmyk.sh
│   │   │   └── svg2tiff.sh
│   │   ├── printcolormanager
│   │   │   └── default.nix
│   │   └── proofread
│   │       ├── default.nix
│   │       └── src/
│   └── sergey.nix
└── hosts
    └── tuxedo
        ├── default.nix
        ├── hardware-configuration.nix
        ├── modules
        │   └── llama-cpp.nix
        └── pkgs
            └── i3-battery-popup
                ├── LICENSE
                ├── README.md
                ├── default.nix
                ├── i3-battery-popup
                ├── i3-battery-popup.wav
                ├── screenshot.png
                └── screenshot2.png
```

Это сокращённая карта. Актуальный список отслеживаемых файлов:

```fish
git ls-files
```

### Где что менять

| Задача | Файл |
|---|---|
| Системные настройки и пакеты | `common/default.nix` |
| Настройки ноутбука, сети и питания | `hosts/tuxedo/default.nix` |
| Пользовательские пакеты | `home/sergey.nix` |
| Настройки Fish | `home/modules/fish.nix` |
| Настройки i3 | `home/modules/i3.nix` |
| Пакеты Emacs | `common/modules/emacs.nix` |
| Поведение Emacs | `home/configs/emacs/init.el` |
| TeX Live и LaTeX | `home/modules/latex.nix` |
| Локальный LLM-сервер | `hosts/tuxedo/module/llama-cpp.nix` |
| Зависимости flake | `flake.nix` |

При расхождении документации с активной конфигурацией приоритет имеют исходные файлы и `flake.lock`.

## Повседневная работа

Команды ниже рассчитаны на Fish и запуск из корня репозитория:

```fish
cd ~/nixos-config
```

### 1. Проверить изменения

```fish
git status --short
git diff
```

Если добавлен новый файл, необходимый для сборки Git-based flake, добавьте его в индекс:

```fish
git add путь/к/новому-файлу.nix
```

Отслеживаемые файлы можно проверять и собирать до коммита. Перед добавлением новых файлов убедитесь, что они не содержат секретов или результатов сборки.

### 2. Проверить конфигурацию

```fish
nix flake show
nix flake check --no-build
```

Затем выполните сборку без активации:

```fish
sudo nixos-rebuild build --flake .#tuxedo
```

При ошибке для подробной диагностики:

```fish
sudo nixos-rebuild build --flake .#tuxedo --show-trace
```

### 3. Применить изменения

Для временной активации без изменения загрузочного поколения:

```fish
sudo nixos-rebuild test --flake .#tuxedo
```

Для обычной активации:

```fish
sudo nixos-rebuild switch --flake .#tuxedo
```

После `test` проверьте работу изменённых компонентов. Для сохранения конфигурации как загрузочного поколения выполните
`switch`.

### 4. Зафиксировать изменения

```fish
git status
git add -u
git diff --cached
git commit -m "Update NixOS configuration"
```

Новые файлы, которые ещё не добавлены в индекс, добавляйте явно с помощью `git add путь/к/файлу`.

## Обновление зависимостей

Из корня репозитория:

```fish
nix flake update
git diff flake.lock
sudo nixos-rebuild build --flake .#tuxedo
sudo nixos-rebuild test --flake .#tuxedo
```

Если система работает корректно:

```fish
sudo nixos-rebuild switch --flake .#tuxedo
git add flake.lock
git diff --cached
git commit -m "Update flake inputs"
```

Для перехода на другой выпуск NixOS и Home Manager сначала изучите примечания к выпуску, затем измените соответствующие ветки в `flake.nix` и обновите `flake.lock`.

### State versions

В описанной конфигурации установлены:

```nix
system.stateVersion = "21.11";
home.stateVersion = "24.11";
```

Это параметры совместимости состояния, а не номера текущих версий пакетов. **Не изменяйте их автоматически при обновлении.**

## Локальная языковая модель

Сервер `llama.cpp` настроен для локальной работы с моделью Qwen3.5. Конфигурация находится в:

```text
hosts/tuxedo/module/llama-cpp.nix
```

Адрес API:

```text
http://127.0.0.1:8080
```

Управление службой:

```fish
sudo systemctl start llama-cpp
systemctl status llama-cpp
sudo systemctl stop llama-cpp
```

Просмотр журнала:

```fish
journalctl -u llama-cpp -f
```

Проверка API:

```fish
curl -s http://127.0.0.1:8080/v1/models | jq
```

Модель хранится вне репозитория. Доступность API и поддержка вызовов инструментов зависят от работающего сервера, его версии и конфигурации.

## Резервное копирование

Для резервного копирования используется Restic. В конфигурации хоста описаны алиасы для работы с репозиторием на внешнем накопителе.

Перед запуском убедитесь, что нужный накопитель подключён и смонтирован.

```fish
restic-home-update
```

Список снимков:

```fish
restic-snapshots
```

Проверка репозитория:

```fish
restic-home check
```

Наличие алиасов само по себе не означает, что резервное копирование запускается автоматически.

## Диагностика и откат

### Состояние системы

```fish
nixos-version
uname -a
nix flake metadata
systemctl --failed
```

Ошибки текущей загрузки:

```fish
journalctl -b -p err
```

Состояние Home Manager:

```fish
systemctl status home-manager-sergey.service
journalctl -u home-manager-sergey.service -b
```

### Поколения и откат

Список поколений:

```fish
sudo nix-env --list-generations -p /nix/var/nix/profiles/system
```

Откат к предыдущему поколению:

```fish
sudo nixos-rebuild switch --rollback
```

Предыдущее поколение также можно выбрать в меню systemd-boot.

Откат системного поколения не восстанавливает пользовательские файлы и не заменяет резервную копию.

## Внешние данные и секреты

Некоторые данные хранятся вне репозитория:

| Данные | Расположение |
|---|---|
| Пароли Wi-Fi | `/etc/nixos/secrets/wifi.env` |
| Файлы локальных моделей | `/var/lib/llama-models/` |
| SSH-ключи | `~/.ssh/` |
| Резервные копии | Внешний накопитель |

Не добавляйте секреты в Git, Nix-файлы, README или запросы к внешним LLM. При восстановлении системы внешние данные и секреты необходимо восстановить отдельно.

## Работа с агентами

Правила для агентов и карта архитектуры находятся в
[`AGENTS.md`](AGENTS.md).

Для небольшой задачи агенту обычно достаточно этого файла, соответствующего модуля и связанных импортов. Передавайте дополнительные файлы по необходимости, исключая секреты.
