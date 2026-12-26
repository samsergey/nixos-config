# ============================================================================
# modules/latex.nix — TeX Live, шрифты и утилиты для работы с LaTeX
# ============================================================================
# Импортируется в home/sergey.nix.
# Устанавливает в пользовательский профиль:
#   - шрифты для LaTeX (CM Unicode, Old Standard, PT Serif/Sans/Mono)
#   - утилиты для работы с PDF/PostScript (ghostscript, poppler-utils, img2pdf)
#   - colord (ICC-профили для управления цветом, в т.ч. FOGRA)
#   - TeX Live (texliveSmall) с набором пакетов и кастомным printcolormanager
#
# ИСПОЛЬЗУЕТСЯ СОВРЕМЕННЫЙ ИНТЕРФЕЙС texliveSmall.withPackages
# (texlive.combine устарел и будет удалён в NixOS 27.05).
#
# КАСТОМНЫЙ ПАКЕТ printcolormanager:
#   - Деривация в ../pkgs/printcolormanager.nix
#   - Устанавливает .sty в output "tex" (требование withPackages)
#   - Обходит ошибку _assignFirst через preHook = ''export out=tex''
# ============================================================================

{ pkgs, ... }:

let
  # Кастомный TeX-пакет printcolormanager (отсутствует в nixpkgs).
  # Деривация определена в ../pkgs/printcolormanager.nix.
  # Устанавливает printcolormanager.sty в $tex/tex/latex/printcolormanager/.
  printcolormanager = pkgs.callPackage ../pkgs/printcolormanager {};
  # Подготовка изображений к печати
  preprint = pkgs.callPackage ../pkgs/preprint { }; 
in
{
  home = {
    # ── Пакеты ──────────────────────────────────────────────────────────────
    packages = with pkgs; [
      # ─── Шрифты для LaTeX ───
      cm_unicode               # Computer Modern Unicode (кириллица, математика)
      oldstandard              # Old Standard (шрифт для гуманитарных текстов)
      paratype-pt-serif        # PT Serif (кириллица, серифный)
      paratype-pt-sans         # PT Sans (кириллица, без засечек)
      paratype-pt-mono         # PT Mono (кириллица, моноширинный)

      # ─── Утилиты для PDF/PostScript ───
      ghostscript              # Интерпретатор PostScript и PDF
      poppler-utils            # Утилиты для работы с PDF (pdftotext, pdfinfo и т.д.)
      img2pdf                  # Конвертация изображений в PDF без потерь
      colord                   # Управление цветом, ICC-профили (в т.ч. FOGRA)
      preprint                 # Подготовка изображений к печати
      
      # ─── TeX Live ───
      # texliveSmall — базовое окружение TeX Live (scheme-small).
      # withPackages добавляет пакеты из списка ps.
      (texliveSmall.withPackages (ps: with ps; [
        # ── Русский язык и локализация ──
        babel-russian          # Русская локализация для Babel
        hyphen-russian         # Переносы для русского языка
        hyph-utf8              # Переносы в UTF-8

        # ── Презентации и документы ──
        beamer                 # Класс для презентаций
        standalone             # Класс для отдельных рисунков
        tcolorbox              # Цветные рамки и блоки
        titlesec               # Настройка заголовков
        lettrine               # Буквицы (drop caps)
        nowidow                # Защита от висячих строк

        # ── Библиография ──
        biblatex               # Библиография (современный пакет)
        biblatex-gost          # Стиль ГОСТ для biblatex
        biber                  # Процессор библиографии для biblatex
        bib2gls                # Генерация глоссариев из BibTeX

        # ── Глоссарии и индексы ──
        glossaries             # Глоссарии
        glossaries-extra       # Расширения для glossaries
        imakeidx               # Индексы
        xindy                  # Процессор индексов (альтернатива makeindex)
        texcount               # Подсчёт слов в TeX-документах

        # ── Графика и цвет ──
        tikzfill               # Заливка в TikZ
        pdfcol                 # Цвета в PDF
        pdfx                   # PDF/X (стандарт для печати)
        xmpincl                # XMP-метаданные в PDF
        printcolormanager      # Управление цветовыми моделями (CMYK/RGB/Gray)

        # ── Математика ──
        unicode-math           # Математика в Unicode (для LuaLaTeX/XeLaTeX)
        lualatex-math          # Математика для LuaLaTeX

        # ── LuaLaTeX ──
        luacode                # Код Lua в LaTeX
        luacolor               # Цвета для LuaLaTeX
        luatex85               # Совместимость LuaTeX с pdfTeX
        lua-typo               # Типографика для LuaLaTeX
        lua-widow-control      # Контроль висячих строк для LuaLaTeX

        # ── Прочее ──
        charter                # Шрифт Charter
        everypage              # Хуки на каждой странице
        floatflt               # Плавающие объекты (обтекание)
        floatrow               # Настройка плавающих объектов
        ifoddpage              # Проверка чётности страницы
        lastpage               # Ссылка на последнюю страницу
        latexmk                # Автоматизация сборки LaTeX
        listingsutf8           # Листинги в UTF-8
        ncctools               # Утилиты NCC (в т.ч. для русского)
        printlen               # Измерение длины в LaTeX
        scheme-small           # Базовая схема (дублируется, но безопасно)
        vgrid                  # Вертикальная сетка
      ]))
    ];
  };
}
