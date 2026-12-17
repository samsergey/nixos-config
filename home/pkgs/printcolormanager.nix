{ stdenvNoCC, fetchurl, unzip }:

stdenvNoCC.mkDerivation rec {
  pname = "printcolormanager";
  version = "1.0";

  src = fetchurl {
    url = "https://mirrors.ctan.org/macros/latex/contrib/printcolormanager.zip";
    hash = "sha256-32lLq1pwTadysUlpVLLUnLF7ETKJGGKb5Mz3CMKK+Vc=";
  };

  nativeBuildInputs = [ unzip ];

  # Оставляем только "tex", без "out"
  outputs = [ "tex" ];

  # Ключевой трюк: заставляем multiple-outputs.sh использовать tex вместо out
  preHook = ''
    export out=tex
  '';

  unpackPhase = ''
    unzip $src
  '';

  installPhase = ''
    mkdir -p $tex/tex/latex/printcolormanager
    cp printcolormanager/printcolormanager.sty $tex/tex/latex/printcolormanager/
  '';
}
