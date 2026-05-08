{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;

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
          on = [ "T" ];
          run = "shell 'ghostty -e trash-restore' --block";
          desc = "Restore from trash";
        }
        {
          on = [ "g" "m" ];
          run = "cd /data/Music/";
          desc = "Go to Music";
        }
      ];
    };
  };
}
