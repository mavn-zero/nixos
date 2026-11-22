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
    gpu-screen-recorder-gtk
    hypridle
    hyprlock
    hyprpolkitagent
    hyprsunset
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    libnotify
    lm_sensors
    pciutils
    texlive.combined.scheme-full
    texlab
    tree
    usbutils
    wget
    wl-clipboard
    vim
    xdg-utils
  ];

  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    gpu-screen-recorder = {
      enable = true;
      # ui.enable = true;
    };
    localsend = {
      enable = true;
      openFirewall = true;
    };
    septabee = {
      enable = true;
      waylandSupport = true;
      offline = true;
    };
    steam = {
      enable = true;
      remotePlay.openFirewall = false;
    };
  };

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
}
