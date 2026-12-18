{ pkgs ? import <nixpkgs> {} }:

let
  modelSrc = pkgs.fetchFromHuggingFace {
    repoId = "p1746-lingua/qwen2.5-gec-7b";
    rev = "ЗАМЕНИТЬ";
    backend = "lfs";
    hash = "sha256-ЗАМЕНИТЬ";
  };

  llamaSrc = pkgs.fetchgit {
    url = "https://github.com/ggerganov/llama.cpp";
    rev = "ЗАМЕНИТЬ";
    hash = "sha256-ЗАМЕНИТЬ";
    fetchSubmodules = true;
  };

  pythonEnv = pkgs.python3.withPackages (ps: with ps; [
    torch transformers safetensors sentencepiece protobuf numpy
  ]);

in
pkgs.stdenv.mkDerivation {
  pname = "qwen2.5-gec-7b-gguf";
  version = "0.1.0";
  dontBuild = true;
  srcs = [ modelSrc llamaSrc ];
  nativeBuildInputs = [ pythonEnv pkgs.llama-cpp ];

  installPhase = ''
    mkdir -p $out/share/models
    LLAMA_DIR=$(echo $srcs | awk '{print $2}')
    python $LLAMA_DIR/convert_hf_to_gguf.py $src \
      --outfile $out/share/models/qwen2.5-gec-7b-f16.gguf
    llama-quantize $out/share/models/qwen2.5-gec-7b-f16.gguf \
      $out/share/models/qwen2.5-gec-7b.Q4_K_M.gguf Q4_K_M
    rm $out/share/models/qwen2.5-gec-7b-f16.gguf
  '';
}
