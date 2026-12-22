{ lib, stdenv, makeBinaryWrapper, fetchurl, dpkg, autoPatchelfHook, makeWrapper
, gtk3, glib, libayatana-appindicator, keybinder3, webkitgtk_4_1, libnotify
, alsa-lib, pulseaudio, jdk }:

stdenv.mkDerivation rec {
  pname = "flclashx";
  version = "0.5.11"; # Укажите актуальную версию

  src = ./FlClashX-linux-amd64.deb; # Путь к скачанному файлу

  nativeBuildInputs = [ makeBinaryWrapper ];

  installPhase = ''
    # ...
  
  '';
 
  buildInputs = [
    gtk3
    glib
    libayatana-appindicator
    keybinder3
    webkitgtk_4_1
    libnotify
    alsa-lib
    pulseaudio
    jdk
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  preFixup = ''
    addAutoPatchelfSearchPath ${jdk}/lib/openjdk/lib/
  '';
  
  installPhase = ''
      runHook preInstall
  
      mkdir -p $out/bin $out/share/applications $out/share/icons/hicolor/256x256/apps $out/opt/flclashx
      
      # Копируем все файлы приложения
      cp -r opt/* $out/opt/flclashx/ 2>/dev/null || cp -r usr/lib/* $out/opt/flclashx/ 2>/dev/null || true

      # 3. ИЩЕМ БИБЛИОТЕКУ librus t_api.so (сразу после копирования!)
      echo "=== Searching for librust_api.so ==="
      find $out/opt/flclashx -name "librust_api.so"
      echo "=== End search ==="

      # Ищем ГЛАВНЫЙ бинарник (GUI), а не ядро.
      # Обычно он называется FlClashX и лежит в корне.
      GUI_BINARY=$(find $out/opt/flclashx -maxdepth 2 -type f -name "FlClashX" | head -1)
      
      if [ -z "$GUI_BINARY" ]; then
        echo "GUI binary not found! Listing executables:"
        find $out/opt/flclashx -maxdepth 3 -type f -executable
        exit 1
      fi

      makeWrapper ${placeholder "out"}/bin/flclashx-real $out/bin/flclashx \
      --set SOME_VAR "value"

#      makeWrapper "$GUI_BINARY" $out/bin/flclashx \
#    --prefix LD_LIBRARY_PATH : "$out/opt/flclashx/FlClashX/lib:${lib.makeLibraryPath buildInputs}"
  
    echo "=== Searching for binary ==="
    find $out/opt/flclashx -maxdepth 3 -type f -executable
    echo "=== End search ==="
    
    # Копируем .desktop файл, если он есть
    if [ -f usr/share/applications/*.desktop ]; then
      cp usr/share/applications/*.desktop $out/share/applications/
    fi
    
    # Копируем иконку, если она есть
    if [ -f usr/share/icons/hicolor/256x256/apps/*.png ]; then
      cp usr/share/icons/hicolor/256x256/apps/*.png $out/share/icons/hicolor/256x256/apps/
    fi
    
    runHook postInstall
  '';

  meta = with lib; {
    description = "A fork of the multi-platform proxy client FlClash";
    homepage = "https://github.com/flclashx/FlClashX";
    license = licenses.gpl3; # Уточните лицензию на странице проекта
    platforms = [ "x86_64-linux" ];
    mainProgram = "flclashx";
  };
}
