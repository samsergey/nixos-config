{
  description = "Qwen2.5-GEC-7B GGUF derivation";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # 1. Исходная модель (LFS)
        modelSrc = pkgs.fetchFromHuggingFace {
          repoId = "p1746-lingua/qwen2.5-gec-7b";
          rev = "ЗАМЕНИТЬ_НА_АКТУАЛЬНЫЙ_REV";
          backend = "lfs";  # обязательно, backend xet ещё не реализован[citation:2]
          hash = "sha256-ЗАМЕНИТЬ_НА_ХЕШ";
        };

        # 2. Исходники llama.cpp (для convert_hf_to_gguf.py и gguf-py)
        llamaSrc = pkgs.fetchgit {
          url = "https://github.com/ggerganov/llama.cpp";
          rev = "ЗАМЕНИТЬ_НА_АКТУАЛЬНЫЙ_REV";
          hash = "sha256-ЗАМЕНИТЬ_НА_ХЕШ";
          fetchSubmodules = true;
        };

        # 3. Python-среда для конвертации
        pythonEnv = pkgs.python3.withPackages (ps: with ps; [
          torch
          transformers
          safetensors
          sentencepiece
          protobuf
          numpy
        ]);

      in {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "qwen2.5-gec-7b-gguf";
          version = "0.1.0";
          dontBuild = true;

          # Объединяем исходники модели и llama.cpp
          srcs = [ modelSrc llamaSrc ];

          nativeBuildInputs = [ pythonEnv pkgs.llama-cpp ];

          installPhase = ''
            mkdir -p $out/share/models

            # Извлекаем путь к llama.cpp из srcs
            LLAMA_DIR=$(echo $srcs | awk '{print $2}')

            # Конвертация в F16 GGUF
            python $LLAMA_DIR/convert_hf_to_gguf.py \
              $src \
              --outfile $out/share/models/qwen2.5-gec-7b-f16.gguf

            # Квантование до Q4_K_M
            llama-quantize \
              $out/share/models/qwen2.5-gec-7b-f16.gguf \
              $out/share/models/qwen2.5-gec-7b.Q4_K_M.gguf \
              Q4_K_M

            # Удаляем промежуточный F16
            rm $out/share/models/qwen2.5-gec-7b-f16.gguf
          '';
        };
      });
}
