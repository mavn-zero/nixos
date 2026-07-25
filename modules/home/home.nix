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
    android-tools # ADB and fastboot for Android device debugging/sideloading
    scrcpy
    btop # Visual system monitor (CPU, RAM, Network, I/O)
    clang # C/C++ compiler (essential for C projects/vivas)
    gnumake # Build automation tool for parsing Makefiles
    cmake # Cross-platform build system generator
    python3 # Standard Python interpreter for scripts and tooling

    # CLI Essentials
    lazygit # Terminal UI for Git (makes staging and committing faster)
    fzf # Command-line fuzzy finder for history, files, and scripts
    trash-cli # Safe file deletion (moves to trash instead of 'rm -rf')
    # inotify-tools # Monitors file system events (useful for auto-reloading scripts)
    yt-dlp # Advanced CLI tool for downloading audio/video

    # Media & Apps
    ani-cli # CLI tool to search and stream anime
    blender # 3D creation suite
    kdePackages.kdenlive # FOSS video editor
    krita # Digital painting and 2D animation
    lollypop # Modern, lightweight music player
    mpv # Minimalist, highly customizable video/media player
    nicotine-plus # download music
    prismlauncher # A minecraft launcher
    swayimg # Image viewer for wayland
    # vesktop # Discord client wrapper with Vencord built-in
    zathura # Keyboard-driven document viewer (excellent for EPUBs/PDFs)
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default # Zen browser flake

    # Desktop Environment & Shell (Hyprland / Wayland)
    inputs.colorshell.packages.${pkgs.stdenv.hostPlatform.system}.default # Custom shell colors
    cava # Audio Visualizer
    uwsm # Universal Wayland Session Manager (handles Wayland startup)
    pywal16 # Generates terminal/system color palettes based on wallpapers
    swww # Extremely fast, animated wallpaper daemon for Wayland
    pamixer # CLI volume control for PipeWire/PulseAudio (used in keybinds)

    # System UI Fixes (Album Art & Fallback Icons)
    exiftool # Reads/writes file metadata (often used for parsing media tags)
    fastfetch # Fast system info script (the "neofetch" replacement)
    glycin-loaders # Sandboxed image decoders (required for GNOME-based media apps)
    loupe # Modern image viewer (GNOME default)
    papirus-icon-theme # Clean, flat icon theme to ensure apps have proper tray icons
    adwaita-icon-theme # Standard fallback icons (prevents missing icon squares in UI)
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
