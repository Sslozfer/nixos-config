{
  description = "Configuración de NixOS de sslozfer";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
	  
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ytm-player.url = "github:peternaame-boop/ytm-player";
     
  };

  outputs = { self, nixpkgs, home-manager, stylix, ytm-player, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        
        stylix.nixosModules.stylix

        home-manager.nixosModules.home-manager
        {
                  home-manager.useGlobalPkgs = true;
                  home-manager.useUserPackages = true;
                  home-manager.extraSpecialArgs = {
                      inherit ytm-player;
                    };
                  home-manager.users.sslozfer = import ./home.nix;
                  home-manager.backupFileExtension = "backup";
        }
        
      ];
    };
  };
}
