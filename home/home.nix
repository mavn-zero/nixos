{...}: {
  imports = [
    ./packages/ghostty.nix
    ./packages/kitty.nix
    ./packages/yazi.nix
    ./packages/zathura.nix
    ./packages/zsh.nix

    ./packages/packages.nix
    ./packages/theme.nix
  ];

  profiles.ghostty.enable = false;
  profiles.kitty.enable = true;
  profiles.yazi.enable = true;
  profiles.zathura.enable = true;
  profiles.zsh.enable = true; # Don't set to false

  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;
}
