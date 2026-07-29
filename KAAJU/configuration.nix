{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    inputs.silentSDDM.nixosModules.default
  ];

  # --- NIX SETTINGS ---
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.nixos.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
  };
  nixpkgs.config.allowUnfree = true;

  # --- BOOT & KERNEL ---
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages;
    kernelParams = [
      "nvidia-drm.modeset=1"
      "acpi_enforce_resources=lax"
    ];
  };

  # --- SYSTEM CORE ---
  networking = {
    hostName = "KAAJU";
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 2234 ];
    };
  };
  time.timeZone = "Asia/Kolkata";
  services.timesyncd.enable = true;

  services.asusd.enable = true;

  # --- HARDWARE & GRAPHICS (NVIDIA PRIME) ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  services.xserver.wacom.enable = true;

  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # Fingerprint sensor support
  # services.fprintd = {
  #   enable = true;
  #   tod = {
  #     enable = true;
  #     driver = pkgs.libfprint-2-tod1-elan;
  #   };
  # };

  # --- DISPLAY MANAGER & HYPRLAND ---
  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    # settings.General.DisplayServer = "x11";   NOTE Last time it fixed SDDM
  };

  programs.silentSDDM = {
    enable = true;
    theme = "default";
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # --- INPUT & BLUETOOTH ---
  services.libinput.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # --- AUDIO (PIPEWIRE) ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # --- USERS ---
  programs.zsh.enable = true;

  users.users.mavn = {
    isNormalUser = true;
    description = "Mavn";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "render"
    ];
  };

  # --- ENVIRONMENT VARIABLES ---
  environment.sessionVariables = {
    # WLR_NO_HARDWARE_CURSORS = "1";  NOTE I did smthn to these two idk why
    NIXOS_OZONE_WL = "1";
    # WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };

  # SYSTEM PACKAGES
  environment.systemPackages = with pkgs; [
    vim # Emergency editor
    git # Essential for managing this flake/config
    curl # Basic networking tool
    wget # Basic networking tool
    tree # Quick directory visualization

    pciutils # lspci - check hardware on the PCI bus
    usbutils # lsusb - check connected USB devices
    lm_sensors # sensors - monitor CPU temps and fan speeds
    brightnessctl # Control screen backlight from CLI/scripts

    nmap # Network discovery and security auditing
    # tcpdump # CLI packet analyzer for traffic troubleshooting
    # dig # DNS lookup utility

    wl-clipboard # copy/paste support for the terminal
    cliphist # Clipboard history manager (required for your workflow)
    hypridle # Idle management daemon
    hyprlock # Screen locker
    hyprsunset # Blue light filter/gamma adjustment
    xdg-utils # Handlers for opening URLs and file types
    libnotify # Required for notify-send (system alerts)

    hyprpolkitagent # Auth agent for GUI elevation
  ];

  services.logind.settings.Login = {
    lidSwitch = "ignore";
    lidSwitchDocked = "ignore";
    lidSwitchExternalPower = "ignore";
    HandlePowerKey = "suspend";
    LidSwitchIgnoreInhibit = "no";
  };

  # --- FONTS (System-wide UI requirements) ---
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
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };

  programs.steam = {
    enable = true; # Installing steam
    remotePlay.openFirewall = false; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = false; # Open ports in the firewall for Steam Local Network Game Transfers
  };
  programs.localsend = {
    enable = true;
    openFirewall = true; # Opens port 53317 for receiving files
  };

  # --- STORAGE ---
  fileSystems."/home/mavn/data" = {
    device = "/dev/disk/by-uuid/acf98f97-1bad-4567-9282-03c8e1a040a0";
    fsType = "ext4";
    options = [
      "defaults"
      "exec"
      "nofail"
      "noatime"
      "user"
    ];
  };

  system.stateVersion = "25.11"; # version you installed NIX on for the first time. Helps in rollback
}
