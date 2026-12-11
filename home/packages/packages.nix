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
    btop-cuda
    fastfetch
    fzf
    grim
    hyprmag
    lazygit
    loupe # image viewer
    slurp
    tldr
    trash-cli
    matugen
    yt-dlp

    # Media & Apps
    imv
    krita
    libreoffice
    lollypop
    modrinth-app
    nicotine-plus

    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell
    asciiquarium-transparent
    awww
    cava
    neo
    pamixer
    pipes-rs
    swappy # Screenshot editor
    uwsm # Universal window session manager, For SDDM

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
