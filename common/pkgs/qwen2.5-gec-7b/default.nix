{ pkgs ? import <nixpkgs> {} }:

let
  # Используйте fetchgit + fetchLFS для загрузки модели
  modelSrc = pkgs.fetchgit {
    url = "https://huggingface.co/p1746-lingua/qwen2.5-gec-7b";
    rev = "a8e7baac6d46a894e8d71ee04cd753dec2d5091e";
    hash = "sha256-UGm+EWS3GyqUX2+BXwsqKc82op/VG2SXzEtanBdFpa4=";
    fetchLFS = true;  # ключевой параметр
  };

  llamaSrc = pkgs.fetchgit {
    url = "https://github.com/ggerganov/llama.cpp";
    rev = "8142a9c76663bf117b3583eea5c25f170f9e47f6";
    hash = "sha256-IDSqRb0JDGG9nQ+d2MmQJO3D5wZzUuuSBxDyn7eWevM=";
    fetchSubmodules = true;
  };

  pythonEnv = pkgs.python3.withPackages (ps: with ps; [
    torch transformers safetensors sentencepiece protobuf numpy
  ]);

in
pkgs.stdenv.mkDerivation {
  pname = "qwen2.5-gec-7b-gguf";
  version = "0.1.0";

  # Не используйте srcs, передавайте пути через переменные окружения
  dontUnpack = true;

  # Явно передайте пути как переменные окружения
  MODEL_DIR = "${modelSrc}";
  LLAMA_DIR = "${llamaSrc}";

  nativeBuildInputs = [ pythonEnv pkgs.llama-cpp ];

  installPhase = ''
    mkdir -p $out/share/models

    echo "MODEL_DIR=$MODEL_DIR"
    echo "LLAMA_DIR=$LLAMA_DIR"
    ls -la "$MODEL_DIR" | head -10

    # Проверьте наличие config.json
    if [ ! -f "$MODEL_DIR/config.json" ]; then
      echo "ERROR: config.json not found in $MODEL_DIR"
      exit 1
    fi

    python "$LLAMA_DIR/convert_hf_to_gguf.py" \
      "$MODEL_DIR" \
      --outfile "$out/share/models/qwen2.5-gec-7b-f16.gguf"

    llama-quantize \
      "$out/share/models/qwen2.5-gec-7b-f16.gguf" \
      "$out/share/models/qwen2.5-gec-7b.Q4_K_M.gguf" \
      Q4_K_M

    rm "$out/share/models/qwen2.5-gec-7b-f16.gguf"
  '';
}
