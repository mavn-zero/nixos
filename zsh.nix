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
      snvim = "sudoedit";
      rebuild = "sudo nixos-rebuild switch --flake .#KAAJU --impure";
      clean = "sudo nix-collect-garbage -d && sudo nix-store --optimise";
      v = "nvim";
      ls = "eza --icons"; 
    };

    # --- SHELL INIT ---
    interactiveShellInit = ''
      export SUDO_EDITOR="nvim"
      export MANPAGER='nvim +Man!'

      # Fastfetch on launch
      fastfetch

      # Yazi Function
      function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }
    '';
  };

  # --- DECLARATIVE PROMPT & NAVIGATION ---
  # This automatically handles the zsh 'eval' setup silently
  programs.starship.enable = true;
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
