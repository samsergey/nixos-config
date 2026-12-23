# ============================================================================
# modules/mime.nix — ассоциации файлов и приложений (MIME)
# ============================================================================
# Импортируется в home/sergey.nix.
# xdg.mimeApps.defaultApplications задаёт, какое приложение открывает файл
# данного MIME-типа по умолчанию (при двойном клике, из файлового менеджера,
# из xdg-open и т.д.).
#
# ВАЖНО: имя .desktop файла должно совпадать с тем, что установлено в системе.
# Проверить можно командой: ls /run/current-system/sw/share/applications/
# или: find /nix/store -name "*.desktop" | grep -i <имя>
#
# Приоритет: эта конфигурация создаёт ~/.config/mimeapps.list, который
# переопределяет системные ассоциации.
# ============================================================================

{ ... }:

{
  xdg.mimeApps = {
    enable = true;

    # ── Приложения по умолчанию для MIME-типов ──────────────────────────────
    defaultApplications = {

      # ── Изображения → qview ───────────────────────────────────────────────
      "image/jpg" = "qview.desktop";
      "image/jpeg" = "qview.desktop";
      "image/png" = "qview.desktop";
      "image/gif" = "qview.desktop";
      "image/webp" = "qview.desktop";
      "image/bmp" = "qview.desktop";
      "image/tiff" = "qview.desktop";
      "image/svg" = "qview.desktop";

      # ── Документы PDF → Evince ────────────────────────────────────────────
      # Основные документы PDF
      "application/pdf" = "org.gnome.Evince.desktop";
      "application/x-bzpdf" = "org.gnome.Evince.desktop";
      "application/x-gzpdf" = "org.gnome.Evince.desktop";
      "application/x-xzpdf" = "org.gnome.Evince.desktop";
      "application/x-ext-pdf" = "org.gnome.Evince.desktop";

      # ── PostScript → Evince ───────────────────────────────────────────────
      "application/postscript" = "org.gnome.Evince.desktop";
      "application/x-bzpostscript" = "org.gnome.Evince.desktop";
      "application/x-gzpostscript" = "org.gnome.Evince.desktop";
      "application/x-ext-ps" = "org.gnome.Evince.desktop";

      # ── EPS / Illustrator → Evince ────────────────────────────────────────
      "application/illustrator" = "org.gnome.Evince.desktop";
      "image/x-eps" = "org.gnome.Evince.desktop";
      "image/x-bzeps" = "org.gnome.Evince.desktop";
      "image/x-gzeps" = "org.gnome.Evince.desktop";
      "application/x-ext-eps" = "org.gnome.Evince.desktop";

      # ── DVI → Evince ──────────────────────────────────────────────────────
      "application/x-dvi" = "org.gnome.Evince.desktop";
      "application/x-bzdvi" = "org.gnome.Evince.desktop";
      "application/x-gzdvi" = "org.gnome.Evince.desktop";
      "application/x-ext-dvi" = "org.gnome.Evince.desktop";

      # ── Форматы комиксов (CBR/CBZ/CB7/CBT) → Evince ───────────────────────
      "application/vnd.comicbook+zip" = "org.gnome.Evince.desktop";
      "application/vnd.comicbook-rar" = "org.gnome.Evince.desktop";
      "application/x-cbr" = "org.gnome.Evince.desktop";
      "application/x-cbz" = "org.gnome.Evince.desktop";
      "application/x-cb7" = "org.gnome.Evince.desktop";
      "application/x-cbt" = "org.gnome.Evince.desktop";
      "application/x-ext-cbr" = "org.gnome.Evince.desktop";
      "application/x-ext-cbz" = "org.gnome.Evince.desktop";
      "application/x-ext-cb7" = "org.gnome.Evince.desktop";
      "application/x-ext-cbt" = "org.gnome.Evince.desktop";

      # ── DjVu → Evince ─────────────────────────────────────────────────────
      "image/vnd.djvu" = "org.gnome.Evince.desktop";
      "image/vnd.djvu+multipage" = "org.gnome.Evince.desktop";
      "application/x-ext-djv" = "org.gnome.Evince.desktop";
      "application/x-ext-djvu" = "org.gnome.Evince.desktop";

      # ── XPS / OXPS → Evince ───────────────────────────────────────────────
      "application/oxps" = "org.gnome.Evince.desktop";
      "application/vnd.ms-xpsdocument" = "org.gnome.Evince.desktop";

      # ── Видео → VLC ───────────────────────────────────────────────────────
      "video/mp4" = "vlc.desktop";
      "video/x-msvideo" = "vlc.desktop";       # .avi
      "video/x-matroska" = "vlc.desktop";      # .mkv
      "video/quicktime" = "vlc.desktop";       # .mov
      "video/x-ms-wmv" = "vlc.desktop";        # .wmv
      "video/mpeg" = "vlc.desktop";            # .mpeg/.mpg
      "video/webm" = "vlc.desktop";
      "video/x-flv" = "vlc.desktop";           # .flv
      "video/ogg" = "vlc.desktop";             # .ogv

      # ── Аудио → VLC ───────────────────────────────────────────────────────
      "audio/mpeg" = "vlc.desktop";            # .mp3
      "audio/x-wav" = "vlc.desktop";           # .wav
      "audio/flac" = "vlc.desktop";            # .flac
      "audio/ogg" = "vlc.desktop";             # .ogg/.oga
      "audio/mp4" = "vlc.desktop";             # .m4a
      "audio/x-ms-wma" = "vlc.desktop";        # .wma
      "audio/aac" = "vlc.desktop";

      # ── Плейлисты и потоки → VLC ──────────────────────────────────────────
      "audio/x-mpegurl" = "vlc.desktop";       # .m3u
      "audio/x-scpls" = "vlc.desktop";         # .pls

      # ── Текстовые файлы → Emacs Client ────────────────────────────────────
      # Открываются в уже запущенном демоне Emacs (emacsclient).
      # Требует запущенного Emacs daemon (programs.emacs в home/sergey.nix
      # или services.emacs в системе).
      "text/plain" = "emacsclient.desktop";      # .txt и другие простые текстовые
      "text/markdown" = "emacsclient.desktop";   # .md
      "text/x-org" = "emacsclient.desktop";      # .org (Org-mode)
      "text/x-nix" = "emacsclient.desktop";      # .nix
      "text/x-script.python" = "emacsclient.desktop"; # .py (если нужно)
      "text/x-shellscript" = "emacsclient.desktop";   # .sh
      "text/x-csrc" = "emacsclient.desktop";     # .c
      "text/x-chdr" = "emacsclient.desktop";     # .h
      "text/x-c++src" = "emacsclient.desktop";   # .cpp
      "text/xml" = "emacsclient.desktop";        # .xml (по желанию)
      "application/json" = "emacsclient.desktop"; # .json (опционально)
    };
  };
}
