{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.zsh.enable = lib.mkEnableOption "Zsh environment with Starship and Zoxide";
  };

  config = lib.mkIf config.profiles.zsh.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "sudo"
          "extract"
        ];
      };

      # Aliases
      shellAliases = {
        update = "nix flake update";
        rebuild = "cd /etc/nixos && sudo nixos-rebuild switch --flake .#KAAJU";
        clean = "sudo nix-collect-garbage -d && sudo nix-store --optimise";
      };

      # Shell init
      initContent = ''
        export EDITOR="nvim"
        export VISUAL="nvim"
        export SUDO_EDITOR="nvim"
        export MANPAGER="nvim +Man!"
      '';
    };

    programs.starship.enable = true;

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
