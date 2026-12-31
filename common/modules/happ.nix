{inputs, ...}:

{
  imports = [ inputs.happ-nix.nixosModules.default ];
 
  programs.happ = {
    enable = true;
    tunMode.enable = true;
  };

  # imports = [ inputs.happ-cli.nixosModules.default ];
  
  # services.happ-cli = {
  #   enable = true;
  #   mode = "tun";
  #   checkURL = "https://www.gstatic.com/generate_204";
  #   failover = true;        # автоматическое переключение при сбое
  #   autoUpdate = true;      # автоматическое обновление подписок
  # };
}
