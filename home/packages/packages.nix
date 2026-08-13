{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    # Dev Tools
    android-tools
    scrcpy
    btop
    gnumake
    cmake
    python3
    clang

    # CLI Essentials
    lazygit
    fzf
    trash-cli
    yt-dlp
    inputs.caelestia-shell.packages."${pkgs.stdenv.hostPlatform.system}".with-cli

    # Media & Apps
    ani-cli
    blender
    # kdePackages.kdenlive
    krita
    lollypop
    mpv
    nicotine-plus
    prismlauncher
    imv
    zathura
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Desktop Environment & Shell (Hyprland / Wayland)
    cava
    uwsm
    pywal16
    awww
    pamixer
    swappy
    libqalculate

    # System UI Fixes
    fastfetch
    glycin-loaders
    loupe
    papirus-icon-theme
    adwaita-icon-theme

    # CyberSec
    exiftool
  ];
}
