{
  inputs,
  pkgs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    adw-gtk3
    brightnessctl
    cliphist
    curl
    git
    gpu-screen-recorder-gtk
    hyprpolkitagent
    hyprsunset
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.nvf.packages.${pkgs.stdenv.hostPlatform.system}.default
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

  programs = {
    dconf.enable = true;
    zsh.enable = true;
    zoxide.enable = true;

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
      openFirewall = false;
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
    gamemode.enable = true;
  };

  fonts = {
    packages = with pkgs; [
      nerd-fonts.symbols-only
      cantarell-fonts
      noto-fonts
      material-symbols
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Cantarell"
        "Noto Sans"
      ];
      monospace = [
        "Noto Sans Mono"
        "Symbols Nerd Font Mono"
      ];
    };
  };
}
