{
  description = "System flake.nix config";

  nixConfig = {
    extra-substituters = ["https://noctalia.cachix.org"];
    extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
  };

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iris.url = "github:mavn-zero/iris";

    noctalia.url = "github:noctalia-dev/noctalia/v5.7.0";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    nix-packages = {
      url = "github:DanielTallon/nix-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    septabee-nix = {
      url = "git+https://codeberg.org/JuxGD/septabee-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    yazi-recycle-bin = {
      url = "github:uhs-robert/recycle-bin.yazi";
      flake = false;
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    self,
    iris,
    home-manager,
    nixpkgs,
    nvf,
    septabee-nix,
    zen-browser,
    ...
  } @ inputs: {
    nixosConfigurations.KAAJU = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = {inherit inputs self;};
      modules = [
        ./KAAJU/configuration.nix
        nvf.nixosModules.default

        septabee-nix.nixosModules.default

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {inherit inputs;};

          home-manager.users.mavn = {
            imports = [
              ./home/home.nix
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
