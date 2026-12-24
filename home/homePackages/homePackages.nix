{
  pkgs,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    # Dev Tools
    android-tools
    ffmpeg
    scrcpy
    python3
    clang
    rustc

    # CLI Essentials
    bat
    btop-cuda
    eza
    fastfetch
    fd
    fzf
    grim
    jq
    lazygit
    ripgrep
    slurp
    tldr
    trash-cli
    matugen
    yt-dlp

    # Media & Apps
    swayimg
    krita
    libreoffice
    # lollypop
    # modrinth-app
    # nicotine-plus
    zenity

    inputs.iris.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell
    asciiquarium-transparent
    awww
    cava
    neo
    pamixer
    pipes-rs
    swappy # Screenshot editor
    # uwsm # Universal window session manager, For SDDM

    # System UI Fixes
    adwaita-icon-theme
  ];

  programs = {
    git = {
      enable = true;
      settings.user = {
        name = "mavn-zero";
        email = "mavn.arc@gmail.com";
      };
    };

    mpv = {
      enable = true;
      config = {
        save-position-on-quit = true;
        hwdec = "auto";
      };
    };
  };
}
