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
   # 1. Объединение LoRA с базовой моделью
python -c "
from transformers import AutoModelForCausalLM, AutoTokenizer
from peft import PeftModel
import torch

base = '$BASE_MODEL_DIR'
adapter = '$ADAPTER_DIR'
out = '$TMPDIR/merged'

tokenizer = AutoTokenizer.from_pretrained(adapter)
model = AutoModelForCausalLM.from_pretrained(base, torch_dtype=torch.float16, low_cpu_mem_usage=True)
model = PeftModel.from_pretrained(model, adapter)
model = model.merge_and_unload()
model.save_pretrained(out, safe_serialization=True)
tokenizer.save_pretrained(out)
"

# 2. Конвертация объединённой модели в GGUF F16
python "$LLAMA_DIR/convert_hf_to_gguf.py" \
  "$TMPDIR/merged" \
  --outfile "$TMPDIR/qwen2.5-gec-7b-f16.gguf"

# 3. Квантование до Q4_K_M
llama-quantize \
  "$TMPDIR/qwen2.5-gec-7b-f16.gguf" \
  "$out/share/models/qwen2.5-gec-7b.Q4_K_M.gguf" \
  Q4_K_M
  '';
}
