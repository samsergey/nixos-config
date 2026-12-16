{ pkgs, ... }:

let
  printcolormanager = pkgs.callPackage ../pkgs/printcolormanager.nix {};
in
{
  home = {
    packages = with pkgs; [
      # ─── Шрифты ───
      cm_unicode
      oldstandard
      paratype-pt-serif
      paratype-pt-sans
      paratype-pt-mono
      
      ghostscript
      poppler-utils
      img2pdf
      colord
      
      # ─── TeX Live ─── 
      (texliveSmall.withPackages (ps: with ps; [
        babel-russian
        beamer
        bib2gls
        biber
        biblatex
        biblatex-gost
        charter
        everypage
        floatflt
        floatrow
        glossaries
        glossaries-extra
        hyph-utf8
        hyphen-russian
        ifoddpage
        imakeidx
        lastpage
        latexmk
        lettrine
        listingsutf8
        lua-typo
        lua-widow-control
        luacode
        luacolor
        lualatex-math
        luatex85
        ncctools
        nowidow
        pdfcol
        pdfx
        printcolormanager
        printlen
        scheme-small
        standalone
        tcolorbox
        texcount
        tikzfill
        titlesec
        unicode-math
        vgrid
        xindy
        xmpincl
      ]))
    ];
  };
}
