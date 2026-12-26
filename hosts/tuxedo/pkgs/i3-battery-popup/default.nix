{ pkgs ? import <nixpkgs> {} }:

pkgs.writeShellApplication {
  name = "i3-battery-popup";
  runtimeInputs = with pkgs; [
    i3
    gawk
    pulseaudio
    mpvScripts.mpv-notify-send
  ];
  text = builtins.readFile ./src/i3-battery-popup;
}
