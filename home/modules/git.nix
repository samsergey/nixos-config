# ============================================================================
# modules/git.nix — настройки Git для пользователя sergey (Home Manager)
# ============================================================================
# Импортируется в home/sergey.nix.
# Аутентификация: SSH (не HTTPS), поэтому credential helper не используется.
#   - URL https://github.com/... автоматически заменяются на git@github.com:...
#     (удобно при копировании команд git clone из документации).
#   - SSH-ключ должен быть настроен и добавлен в GitHub (Settings → SSH keys).
#
# ВАЖНО: Git должен быть также в environment.systemPackages (common/default.nix),
# иначе nixos-rebuild --flake не сможет работать (flake видит только Git-файлы).
# ============================================================================

{ pkgs, ... }:

{
  # ── Пакеты ────────────────────────────────────────────────────────────────
  # В Home Manager пакеты устанавливаются через home.packages.
  # gh (GitHub CLI) закомментирован, так как аутентификация через SSH,
  # а не через gh auth git-credential. Раскомментируйте, если нужен gh CLI.
  home.packages = with pkgs; [
    git-lfs
  ];

  # ── Git ───────────────────────────────────────────────────────────────────
  programs.git = {
    enable = true;

    settings = {
      # ── Идентификация пользователя ──
      user = {
        name = "Sergey Samoylenko";
        email = "samsergey@yandex.ru";
      };

      # ── HTTP ──
      # HTTP/1.1 вместо HTTP/2: устраняет проблемы с некоторыми прокси
      # и серверами, которые некорректно обрабатывают HTTP/2.
      http = {
        version = "HTTP/1.1";
      };

      # ── Автозамена HTTPS-URL на SSH для GitHub ──
      # При клонировании или работе с https://github.com/... Git автоматически
      # использует git@github.com:... (SSH). Это позволяет копировать команды
      # из документации (где обычно HTTPS-URL) и работать через SSH-ключ.
      # Аналогично для gist.github.com.
      url."git@github.com:".insteadOf = [
        "https://github.com/"
        "https://gist.github.com/"
      ];
    };

    # ── Git LFS ───────────────────────────────────────────────────────────────
    # Включает поддержку Git Large File Storage (фильтры clean/smudge/process).
    # Пакет git-lfs должен быть установлен (в Home Manager включается автоматически
    # при lfs.enable = true).
    lfs = {
      enable = true;
      package = null;
    };
  };
}
