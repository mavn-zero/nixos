{
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    ./packages/kitty.nix
    ./packages/nvim.nix
    ./packages/yazi.nix
    ./packages/zathura.nix
    ./packages/zsh.nix
  ];

  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11";

  home.sessionVariables = {
    XCURSOR_THEME = "GoogleDot-Blue";
    XCURSOR_SIZE = "24";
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
      src = ../themes/cursors/GoogleDot-Blue;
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
  };

  # --- PACKAGES ---
  home.packages = with pkgs; [
    # Dev Tools
    clang
    gnumake
    cmake
    python3
    android-tools
    btop

    # CLI Essentials
    eza
    ripgrep
    lazygit
    fzf
    trash-cli
    inotify-tools

    # Media & Apps
    ani-cli
    yt-dlp
    blender
    lollypop
    mpv
    imv
    localsend
    vesktop
    zathura
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell
    inputs.colorshell.packages.${pkgs.stdenv.hostPlatform.system}.default
    uwsm
    pywal16
    swww
    pamixer

    # System UI Fixes (Album Art & Fallback Icons)
    exiftool
    fastfetch
    tree
    glycin-loaders
    loupe
    papirus-icon-theme
    adwaita-icon-theme
  ];

  programs.mpv = {
    enable = true;
    config = {
      save-position-on-quit = true;
      hwdec = "auto";
    };
  };

  # --- SYSTEMD RULES (Colorshell Socket) ---
  systemd.user.tmpfiles.rules = [
    "d %t/colorshell 0700 - - -"
  ];
}
