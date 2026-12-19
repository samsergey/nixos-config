{ lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    jq
  ];
  
  services.llama-cpp = {
    enable = true;

    # Строковый путь к существующему файлу, а не включение модели в Nix store.
    # 1b0ac637dfa092bbba2793977db9485a40c4f8b42df5fe342f0076d61b66ae83
    model = "/var/lib/llama-models/Qwen3.5-35B-A3B-UD-Q4_K_XL.gguf";

    host = "127.0.0.1";
    port = 8080;
    openFirewall = false;

    extraFlags = [
      "--threads" "8"
      "--ctx-size" "8192"
      "--parallel" "1"
      "--n-gpu-layers" "0"
      "--reasoning" "off"
    ];
  };

  # Убираем запуск при загрузке; служба запускается вручную.
  systemd.services.llama-cpp.wantedBy = lib.mkForce [ ];
}
