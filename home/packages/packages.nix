{
  pkgs,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    # Dev Tools
    android-tools
    scrcpy
    python3
    clang
    rustc
    cargo
    rust-analyzer
    rustfmt
    clippy

    # CLI Essentials
    btop
    fastfetch
    fzf
    lazygit
    loupe # image viewer
    quickshell
    tldr
    trash-cli
    wallust
    yt-dlp

    # Media & Apps
    ani-cli
    imv
    krita
    libreoffice
    lollypop
    mpv
    nicotine-plus
    prismlauncher
    zathura

    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell
    cava
    uwsm # Universal window session manager, For SDDM
    awww
    pamixer
    swappy # Screenshot editor

    # System UI Fixes
    adwaita-icon-theme
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "mavn-zero";
      email = "mavn.arc@gmail.com";
    };
  };

  programs.mpv = {
    enable = true;
    config = {
      save-position-on-quit = true;
      hwdec = "auto";
    };
  };
}
