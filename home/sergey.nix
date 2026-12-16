{ pkgs, ... }:

let
  emacsBuild = import ../modules/emacs.nix { inherit pkgs; };
in
{
  imports = [
    ../modules/git.nix
    ../modules/haskell.nix
    ../modules/latex.nix
    ../modules/mime.nix
  ];

  home.stateVersion = "24.11";

  programs.emacs = {
    enable = true;
    package = emacsBuild.user;
  };

  home.packages = with pkgs; [
    axel
    hardinfo2
    lxterminal
    pcmanfm
    xarchiver
    networkmanagerapplet
    wpa_supplicant_gui

    automirror
    autotiling
    dmenu
    i3blocks
    lxappearance
    lxqt.lxqt-policykit
    rofi
    xkill
    xlayoutdisplay

    arc-theme
    numix-icon-theme-circle
    whitesur-gtk-theme
    whitesur-icon-theme

    cmake
    darcs
    golly
    wxmaxima
    julia-bin
    julia-mono
    jupyter

    evince
    qpdf
    libreoffice
    hunspell
    hunspellDicts.ru-ru
    hunspellDicts.en-us
    pandoc

    dejavu_fonts
    noto-fonts
    hasklig

    feh
    ghostscript
    gimp
    gnuplot
    imagemagick
    inkscape
    peek
    qview
    scrot
    shutter

    alsa-tools
    alsa-utils
    audacity
    easyeffects
    ffmpeg
    libmpeg2
    mplayer
    pavucontrol
    vlc

    chromium
    vivaldi
    yandex-disk
    zoom-us
  ];

  home.file = {
    ".config/i3/config".source = ../modules/i3/config;
    ".config/i3/nixos-wp2.png".source = ../modules/i3/nixos-wp2.png;
    ".config/i3blocks/conf".source = ../modules/i3blocks/conf;
    ".config/i3status/conf".source = ../modules/i3status/conf;
  };

  fonts.fontconfig.enable = true;

  xfconf.settings.xfce4-power-manager = {
    "xfce4-power-manager/logind-handle-lid-switch" = true;
    "xfce4-power-manager/lock-screen-suspend-hibernate" = false;
  };
}
