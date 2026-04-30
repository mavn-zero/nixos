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
          on = [ "R" ];
          run = "plugin recycle-bin";
          desc = "Open Recycle Bin";
        }
      ];
    };
  };
}
