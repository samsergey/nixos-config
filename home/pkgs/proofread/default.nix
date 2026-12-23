{ emacsPackages }:

emacsPackages.trivialBuild {
  pname = "proofread";
  version = "0.1.0";

  src = ./src;

  packageRequires = with emacsPackages; [
    gptel
    markdown-mode
  ];
}
