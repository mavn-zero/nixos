{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.ghostty.enable = lib.mkEnableOption "Ghostty terminal emulator";
  };

  config = lib.mkIf config.profiles.ghostty.enable {
    programs.ghostty = {
      enable = true;

      settings = {
        background-opacity = 0.4;
        background-blur = true;
        theme = "Catppuccin Mocha";
        window-decoration = false;

        # Delete word behind
        keybind = "ctrl+backspace=text:\\x17";
      };
    };
  };
}
