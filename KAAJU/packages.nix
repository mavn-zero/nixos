{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    vim
    git
    curl
    wget
    tree
    pciutils
    usbutils
    lm_sensors
    brightnessctl
    nmap
    wl-clipboard
    swaynotificationcenter
    cliphist
    hypridle
    hyprlock
    hyprsunset
    xdg-utils
    libnotify
    hyprpolkitagent
  ];

  fonts = {
    packages = with pkgs; [
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      cantarell-fonts
      noto-fonts
      material-symbols
      nerd-fonts.caskaydia-cove
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Cantarell"
        "Noto Sans"
      ];
      monospace = ["JetBrainsMono Nerd Font"];
    };
  };

  programs.steam.enable = true;
  programs.steam.remotePlay.openFirewall = false;

  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
}
