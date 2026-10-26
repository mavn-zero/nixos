{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.yazi.enable = lib.mkEnableOption "Yazi file manager";
  };

  config = lib.mkIf config.profiles.yazi.enable {
    home.packages = with pkgs; [
      trash-cli
      libnotify
    ];

    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";

      plugins = {
        recycle-bin = pkgs.fetchFromGitHub {
          owner = "uhs-robert";
          repo = "recycle-bin.yazi";
          rev = "main";
          sha256 = "sha256-lpxTGWA15szM5VJ+qvV2+GTg7HXiZaZfyWyjeNMsTSM=";
        };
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
            run = ''shell 'awww img "$1" --transition-type center && wallust run "$1" && notify-send "Theme Updated" "Colors applied from $1"' --orphan'';
            desc = "Set wallpaper and update colors";
          }
        ];
      };
    };
  };
}
