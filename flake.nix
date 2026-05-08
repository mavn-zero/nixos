{
  description = "Mavn's Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";

    colorshell.url = "path:./modules/mavnix";
    colorshell.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-25.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim/nixos-25.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      zen-browser,
      home-manager,
      colorshell,
      nixvim,
      ...
    }@inputs:
    {
      nixosConfigurations.KAAJU = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = { inherit inputs; };
        modules = [
          ./KAAJU/configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };

            home-manager.users.mavn = {
              imports = [
                ./modules/home/home.nix
                nixvim.homeModules.nixvim
              ];
            };
          }

          {
            nixpkgs.config.allowUnfree = true;
          }
        ];
      };
    };
}
