{
  ...
}:

{
  imports = [
    # Your individual app configs
    ./packages/kitty.nix
    ./packages/nvim.nix
    ./packages/yazi.nix
    ./packages/zathura.nix
    ./packages/zsh.nix

    # Your newly separated modules
    ./packages/packages.nix
    ./packages/theme.nix
  ];

  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  # --- DOTFILES SYMLINKING ---
  # This recursively symlinks everything in ./dots/hypr to ~/.config/hypr
  # xdg.configFile."hypr".source = ./dots/hypr;

  # --- CORE PROGRAMS ---
  programs.git = {
    enable = true;
    settings.user = {
      name = "mavn-zero";
      email = "mavn.arc@gmail.com";
    };
  };

  programs.mpv = {
    enable = true;
    config = {
      save-position-on-quit = true;
      hwdec = "auto";
    };
  };
}
