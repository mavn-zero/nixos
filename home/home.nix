{...}: {
  imports = [
    ./packages/kitty.nix
    ./packages/yazi.nix
    ./packages/zathura.nix
    ./packages/zsh.nix

    ./packages/packages.nix
    ./packages/theme.nix
  ];

  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;
}
