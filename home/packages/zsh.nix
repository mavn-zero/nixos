{pkgs, ...}: {
  programs.zsh = {
    enable = true;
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

  # Starship
  programs.starship.enable = true;
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
