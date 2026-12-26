{ lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    jq
  ];

  services.llama-cpp = {
    enable = true;
    openFirewall = false;

    settings = {
      model = "/var/lib/llama-models/Qwen3.5-35B-A3B-UD-Q4_K_XL.gguf";
      host = "127.0.0.1";
      port = 8080;
      threads = 8;
      ctx-size = 32768g;
      parallel = 1;
      n-gpu-layers = 0;
      reasoning = false;
    };
  };

  systemd.services.llama-cpp.wantedBy = lib.mkForce [ ];
}
