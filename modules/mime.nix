# --------------------------------------------------
# ассоциация файлов и приложений
# --------------------------------------------------
{ ... }:

{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/jpg" = "qview.desktop";
      "image/jpeg" = "qview.desktop";
      "image/png" = "qview.desktop";
      "image/gif" = "qview.desktop";
      "image/webp" = "qview.desktop";
      "image/bmp" = "qview.desktop";
      "image/tiff" = "qview.desktop";
      "image/svg" = "qview.desktop";

      # --- Основные документы PDF ---
      "application/pdf" = "org.gnome.Evince.desktop";
      "application/x-bzpdf" = "org.gnome.Evince.desktop";
      "application/x-gzpdf" = "org.gnome.Evince.desktop";
      "application/x-xzpdf" = "org.gnome.Evince.desktop";
      "application/x-ext-pdf" = "org.gnome.Evince.desktop";
      
      # --- PostScript ---
      "application/postscript" = "org.gnome.Evince.desktop";
      "application/x-bzpostscript" = "org.gnome.Evince.desktop";
      "application/x-gzpostscript" = "org.gnome.Evince.desktop";
      "application/x-ext-ps" = "org.gnome.Evince.desktop";
      
      # --- EPS / Illustrator ---
      "application/illustrator" = "org.gnome.Evince.desktop";
      "image/x-eps" = "org.gnome.Evince.desktop";
      "image/x-bzeps" = "org.gnome.Evince.desktop";
      "image/x-gzeps" = "org.gnome.Evince.desktop";
      "application/x-ext-eps" = "org.gnome.Evince.desktop";
      
      # --- DVI ---
      "application/x-dvi" = "org.gnome.Evince.desktop";
      "application/x-bzdvi" = "org.gnome.Evince.desktop";
      "application/x-gzdvi" = "org.gnome.Evince.desktop";
      "application/x-ext-dvi" = "org.gnome.Evince.desktop";
      
      # --- Форматы комиксов (CBR/CBZ/CB7/CBT) ---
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
      
      # --- DjVu ---
      "image/vnd.djvu" = "org.gnome.Evince.desktop";
      "image/vnd.djvu+multipage" = "org.gnome.Evince.desktop";
      "application/x-ext-djv" = "org.gnome.Evince.desktop";
      "application/x-ext-djvu" = "org.gnome.Evince.desktop";
      
      # --- XPS / OXPS ---
      "application/oxps" = "org.gnome.Evince.desktop";
      "application/vnd.ms-xpsdocument" = "org.gnome.Evince.desktop";

      # --- Видео форматы ---
      "video/mp4" = "vlc.desktop";
      "video/x-msvideo" = "vlc.desktop";       # .avi
      "video/x-matroska" = "vlc.desktop";      # .mkv
      "video/quicktime" = "vlc.desktop";       # .mov
      "video/x-ms-wmv" = "vlc.desktop";        # .wmv
      "video/mpeg" = "vlc.desktop";            # .mpeg/.mpg
      "video/webm" = "vlc.desktop";
      "video/x-flv" = "vlc.desktop";           # .flv
      "video/ogg" = "vlc.desktop";             # .ogv
      
      # --- Аудио форматы ---
      "audio/mpeg" = "vlc.desktop";            # .mp3
      "audio/x-wav" = "vlc.desktop";           # .wav
      "audio/flac" = "vlc.desktop";            # .flac
      "audio/ogg" = "vlc.desktop";             # .ogg/.oga
      "audio/mp4" = "vlc.desktop";             # .m4a
      "audio/x-ms-wma" = "vlc.desktop";        # .wma
      "audio/aac" = "vlc.desktop";
      
      # --- Плейлисты и потоки ---
      "audio/x-mpegurl" = "vlc.desktop";       # .m3u
      "audio/x-scpls" = "vlc.desktop";         # .pls

      # Текстовые файлы → Emacs Client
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
