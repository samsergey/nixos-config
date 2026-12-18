{ pkgs ? import <nixpkgs> {} }:

let

  modelSrc = pkgs.fetchgit {
    url = "https://huggingface.co/p1746-lingua/qwen2.5-gec-7b";
    rev = "a8e7baac6d46a894e8d71ee04cd753dec2d5091e";
    hash = "sha256-UGm+EWS3GyqUX2+BXwsqKc82op/VG2SXzEtanBdFpa4=";
    fetchLFS = true;  # ключевой параметр: включить Git LFS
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

  # Отключить автоматическую распаковку, избежать проблем с несколькими источниками
  dontUnpack = true;

  srcs = [ modelSrc llamaSrc ];

  nativeBuildInputs = [ pythonEnv pkgs.llama-cpp ];

  installPhase = ''

    echo "=== MODEL_DIR contents ==="
    ls -la "$MODEL_DIR"
    echo "=== check config.json ==="
    cat "$MODEL_DIR/config.json" 2>/dev/null || echo "config.json NOT FOUND"

    mkdir -p $out/share/models

    # Извлечь пути к двум источникам из $srcs
    # $srcs — это список путей, разделённых пробелами
    MODEL_DIR=$(echo $srcs | awk '{print $1}')
    LLAMA_DIR=$(echo $srcs | awk '{print $2}')

    # Отладка: убедиться, что пути корректны (можно удалить после успешной сборки)
    echo "MODEL_DIR=$MODEL_DIR"
    echo "LLAMA_DIR=$LLAMA_DIR"
    ls "$MODEL_DIR" | head -5

    # Конвертировать в F16 GGUF
    python "$LLAMA_DIR/convert_hf_to_gguf.py" \
      "$MODEL_DIR" \
      --outfile "$out/share/models/qwen2.5-gec-7b-f16.gguf"

    # Квантовать до Q4_K_M
    llama-quantize \
      "$out/share/models/qwen2.5-gec-7b-f16.gguf" \
      "$out/share/models/qwen2.5-gec-7b.Q4_K_M.gguf" \
      Q4_K_M

    # Удалить промежуточный F16
    rm "$out/share/models/qwen2.5-gec-7b-f16.gguf"
  '';
}
