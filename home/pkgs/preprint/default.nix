{ pkgs ? import <nixpkgs> {} }:

let
  preprint = pkgs.writeShellApplication {
    name = "preprint";
    runtimeInputs = with pkgs; [
      inkscape
      imagemagick
    ];
    text = builtins.readFile ./src/preprint.sh;
  };

  preprint_all = pkgs.writeShellApplication {
    name = "preprint_all";
    runtimeInputs = with pkgs; [
      gawk
      inkscape
      imagemagick
    ];
    text = builtins.readFile ./src/preprint_all.sh;
  };

  batch_preprint = pkgs.writeShellApplication {
    name = "batch_preprint";
    runtimeInputs = with pkgs; [
      inkscape
      imagemagick
    ];
    text = builtins.readFile ./src/batch_preprint.sh;
  };
  
  rgb2cmyk = pkgs.writeShellApplication {
    name = "rgb2cmyk";
    runtimeEnv = {
      PREPRINT_ICC_DIR = ./src/icc;
    };
    runtimeInputs = with pkgs; [
      gawk
      imagemagick
      img2pdf
      colord
      ghostscript
      poppler-utils
    ];
    text = builtins.readFile ./src/rgb2cmyk.sh;
  };

  svg2tiff = pkgs.writeShellApplication {
    name = "svg2tiff";
    runtimeInputs = with pkgs; [
      gawk
      inkscape
      imagemagick
    ];
    text = builtins.readFile ./src/svg2tiff.sh;
  };

in
pkgs.symlinkJoin {
  name = "preprint";
  paths = [
    preprint
    preprint_all
    batch_preprint
    rgb2cmyk
    svg2tiff
  ];
}
