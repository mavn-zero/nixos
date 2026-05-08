{ pkgs, ... }:

{
  programs.zathura = {
    enable = true;
    options = {
      "recolor" = true;
      "recolor-keephue" = true;
      "selection-clipboard" = "clipboard";

      # Use RGBA for the background (30, 30, 46 is Catppuccin Mocha base)
      # The 0.8 at the end is the opacity level (80%)
      "default-bg" = "rgba(30, 30, 46, 0.8)";
      "recolor-lightcolor" = "rgba(30, 30, 46, 0.8)";

      # Foreground stays solid
      "default-fg" = "#cdd6f4";
      "recolor-darkcolor" = "#cdd6f4";
    };
  };
}
