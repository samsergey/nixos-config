{ emacsPackages }:

emacsPackages.trivialBuild {
  pname = "proofread";
  version = "0.1.0";

  src = ./proofread.el;

  packageRequires = with emacsPackages; [
    gptel
    markdown-mode
  ];
}
