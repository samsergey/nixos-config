{ pkgs, ... }:

{
  home = {
    packages = with pkgs; [
      cabal-install
      ghc 
      haskellPackages.ghc-lib-parser
      haskellPackages.haskell-language-server
      haskellPackages.zlib
      hlint
      hpack
      stack
    ];

    file= {
      ".stack/config.yaml".source = ./haskell/config.yaml;
      ".cabal/config".source = ./haskell/config;
    };
  };
}
