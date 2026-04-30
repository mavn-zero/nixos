{ pkgs, lib, inputs, ... }:

{
  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  # --- SESSION VARIABLES (The Stealth Icon Fix) ---
  home.sessionVariables = {
    XCURSOR_THEME = "GoogleDot-Blue";
    XCURSOR_SIZE = "24";
    # Routes apps to your icon themes without forcing a GTK layout takeover
    XDG_DATA_DIRS = "$GDK_PIXBUF_MODULE_FILE:$XDG_DATA_DIRS";
  };

  # --- CURSOR ---
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = "GoogleDot-Blue"; 
    size = 24;
    package = pkgs.stdenv.mkDerivation {
      name = "GoogleDot-Blue";
      src = ./themes/cursors/GoogleDot-Blue; 
      installPhase = ''
        mkdir -p $out/share/icons/GoogleDot-Blue
        cp -r . $out/share/icons/GoogleDot-Blue
      '';
    };
  };

  # --- PROGRAMS ---
  programs = {
    home-manager.enable = true;

    git = {
      enable = true;
      settings.user = {
        name = "mavn-zero";
        email = "mavn.arc@gmail.com";
      };
    };

    ghostty.enable = true;

    yazi = {
      enable = true;
      enableZshIntegration = true;
      plugins.recycle-bin = pkgs.fetchFromGitHub {
        owner = "uhs-robert";
        repo = "recycle-bin.yazi";
        rev = "main"; 
        sha256 = "sha256-lpxTGWA15szM5VJ+qvV2+GTg7HXiZaZfyWyjeNMsTSM=";
      };
      keymap.mgr.prepend_keymap = [
        { on = [ "R" ]; run = "plugin recycle-bin"; desc = "Open Recycle Bin"; }
      ];
    };
  };

  # --- PACKAGES ---
  home.packages = with pkgs; [
    # Dev Tools
    clang gnumake cmake python3 android-tools
    
    # CLI Essentials
    eza ripgrep lazygit fzf trash-cli inotify-tools
    
    # Media & Apps
    mpv imv ani-cli blender yt-dlp zathura
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell
    inputs.colorshell.packages.${pkgs.stdenv.hostPlatform.system}.default
    uwsm pywal16 swww brightnessctl pamixer
    
    # System UI Fixes (Album Art & Fallback Icons)
    glycin-loaders loupe
    papirus-icon-theme adwaita-icon-theme
  ];

  # --- SYSTEMD RULES (Colorshell Socket) ---
  systemd.user.tmpfiles.rules = [
    "d %t/colorshell 0700 - - -"
  ];
}
