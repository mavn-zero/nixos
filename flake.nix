{
  description = "Mavn's Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    colorshell.url = "path:./colorshell-src";
    colorshell.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-25.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim/nixos-25.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
  };

outputs = { self, nixpkgs, zen-browser, home-manager, colorshell, nixvim, ... }@inputs: {
    nixosConfigurations.KAAJU = nixpkgs.lib.nixosSystem {
      # --- ADD THIS LINE TO FIX THE WARNING ---
      system = "x86_64-linux"; 
      
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.mavn = import ./home.nix;
        }
        nixvim.nixosModules.nixvim
        {
          nixpkgs.config.allowUnfree = true;
        }
      ];
    };
  };
}
