{
  inputs,
  pkgs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    brightnessctl
    cliphist
    curl
    git
    hypridle
    hyprlock
    hyprpolkitagent
    hyprsunset
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    libnotify
    lm_sensors
    pciutils
    tree
    usbutils
    wget
    wl-clipboard
    vim
    xdg-utils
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

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
}
