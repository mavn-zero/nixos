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
    trash-cli
    wallust
    yt-dlp

    # Media & Apps
    ani-cli
    (blender.override {
      config.cudaSupport = true;
      config.rocmSupport = false;
    })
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

    # CyberSec
    exiftool
    nmap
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
