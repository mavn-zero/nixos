{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.zathura.enable = lib.mkEnableOption "Zathura PDF viewer with transparent dark mode";
  };

  config = lib.mkIf config.profiles.zathura.enable {
    programs.zathura = {
      enable = true;

      mappings = {
        "i" = "recolor";
      };

      options = {
        "recolor" = true;
        "recolor-keephue" = true;
        "selection-clipboard" = "clipboard";

        "default-bg" = "rgba(30, 30, 46, 0)";

        "recolor-lightcolor" = "rgba(30, 30, 46, 0)";

        "default-fg" = "#cdd6f4";

        "recolor-darkcolor" = "#cdd6f4";
      };
    };
  };
}
