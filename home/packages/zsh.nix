{
  config,
  lib,
  ...
}: {
  options = {
    profiles.zsh.enable = lib.mkEnableOption "Zsh environment with Starship and Zoxide";
  };

  config = lib.mkIf config.profiles.zsh.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion = {
        enable = true;
        highlight = "fg=8";
      };
      syntaxHighlighting.enable = true;

      history = {
        size = 10000;
        save = 10000;
        ignoreDups = true;
        ignoreAllDups = true;
        ignoreSpace = true;
        share = true;
      };

      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "sudo"
          "extract"
        ];
      };

      shellAliases = {
        update = "nix flake update --flake /etc/nixos";
        rebuild = "nh os switch";
        clean = "nh clean all --keep-since 7d --keep 5";
      };

      initContent = ''
        export EDITOR="nvim"
        export VISUAL="nvim"
        export SUDO_EDITOR="nvim"
        export MANPAGER="nvim +Man!"
      '';
    };

    programs.starship = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = ["--cmd cd"];
    };
  };
}
