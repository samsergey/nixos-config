{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
  let
    system = "x86_64-linux";
    # Общий модуль для всех хостов
    commonModules = [
      ./common/default.nix
      #./common/syncthing.nix
      home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.sergey = import ./home/sergey.nix;
      }
    ];
  in {
    nixosConfigurations = {
      tuxedo = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = commonModules ++ [ ./hosts/tuxedo/default.nix ];
      };
      # minipc = nixpkgs.lib.nixosSystem {
      #   inherit system;
      #   specialArgs = { inherit inputs; };
      #   modules = commonModules ++ [ ./hosts/minipc/default.nix ];
      # };
    };
  };
}
