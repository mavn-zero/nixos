{
  config,
  lib,
  inputs,
  ...
}: {
  options = {
    profiles.yazi.enable = lib.mkEnableOption "Yazi file manager";
  };

  config = lib.mkIf config.profiles.yazi.enable {
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";

      plugins = {
        recycle-bin = inputs.yazi-recycle-bin;
      };

      keymap = {
        mgr.prepend_keymap = [
          {
            on = ["T"];
            run = "shell 'kitty -e trash-restore' --block";
            desc = "Restore from trash";
          }
          {
            on = ["g" "p"];
            run = "cd ~/data/Pictures";
            desc = "Go to Pictures";
          }
          {
            on = ["g" "v"];
            run = "cd ~/data/Videos";
            desc = "Go to Videos";
          }
          {
            on = ["g" "m"];
            run = "cd ~/data/Music";
            desc = "Go to Music";
          }
          {
            on = ["g" "n"];
            run = "cd /etc/nixos/";
            desc = "Go to NixOS config";
          }
          {
            on = ["W"];
            run = ''shell 'awww img %s --transition-type random && matugen image "%s" --source-color-index 0 && notify-send "Theme Updated" "Matugen colors applied from %s" || { echo ""; read -p "Command failed. Press Enter to exit..."; }' --orphan'';
            desc = "Set wallpaper and update colors";
          }
        ];
      };
    };
  };
}
