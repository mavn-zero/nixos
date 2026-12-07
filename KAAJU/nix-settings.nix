{...}: {
  nix.settings = {
    warn-dirty = false;
    experimental-features = ["nix-command" "flakes"];

    trusted-users = ["root" "mavn"];

    extra-substituters = ["https://noctalia.cachix.org"];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  nix.optimise.automatic = true;

  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  boot.loader.systemd-boot.configurationLimit = 10;
}
