{...}: {
  imports = [
    ./homePackages/kitty.nix
    ./homePackages/yazi.nix
    ./homePackages/zathura.nix
    ./homePackages/zsh.nix

    ./homePackages/homePackages.nix
    ./themes/theme.nix
  ];

  profiles.kitty.enable = true;
  profiles.yazi.enable = true;
  profiles.zathura.enable = true;
  profiles.zsh.enable = true; # Don't set to false

  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;
}
