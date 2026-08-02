{ pkgs, ... }:

{
  programs.zathura = {
    enable = true;

    mappings = {
      "i" = "recolor";
      "j" = "feedkeys \"<C-Down>\"";
      "k" = "feedkeys \"<C-Up>\"";
      "h" = "feedkeys \"<C-Left>\"";
      "l" = "feedkeys \"<C-Right>\"";
    };

    options = {
      "recolor" = true;
      "recolor-keephue" = true;
      "selection-clipboard" = "clipboard";

      "default-bg" = "rgba(30, 30, 46, 0.8)";
      "recolor-lightcolor" = "rgba(30, 30, 46, 0.8)";

      "default-fg" = "#cdd6f4";
      "recolor-darkcolor" = "#cdd6f4";
    };
  };
}
