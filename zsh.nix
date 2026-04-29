{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    
    ohMyZsh = {
      enable = true;
      plugins = [ "git" "sudo" "extract" ];
    };

    # --- ALIASES ---
    shellAliases = {
      # The Sudoedit Shortcut
      snvim = "sudoedit";
      
      # Maintenance
      rebuild = "sudo nixos-rebuild switch --flake .#KAAJU --impure";
      clean = "sudo nix-collect-garbage -d && sudo nix-store --optimise";
      
      # Quality of Life
      v = "nvim";
      ls = "eza --icons"; 
    };

    # --- SHELL INIT ---
    interactiveShellInit = ''
      # 1. Set Neovim as the system-wide editor for sudoedit
      export SUDO_EDITOR="nvim"
      export MANPAGER='nvim +Man!'

      # 2. Fastfetch (Runs every time you open Ghostty)
      fastfetch

      # 3. Yazi Function
      function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }

      # 4. Tool Initializations
      eval "$(zoxide init zsh)"
      eval "$(starship init zsh)"
    '';
  };
}
