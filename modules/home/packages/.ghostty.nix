{ config, pkgs, ... }:

{
  programs.ghostty = {
    enable = true;
    settings = {
      background-opacity = 0.4;
      background-blur = true;
      theme = "Catppuccin Mocha";
      window-decoration = false;
      # Fixed syntax for the Nix string escape
      keybind = "ctrl+backspace=text:\\x17";
    };
  };
}
