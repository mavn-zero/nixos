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
      "https://ags.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ags.cachix.org-1:naBytBUIl9BPCYpMshT6O7Ww19D+MD6vDskq7Wnt16g="
    ];
  };
  nixpkgs.config.allowUnfree = true;

  # --- BOOT & KERNEL ---
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "nvidia-drm.modeset=1"
      "acpi_enforce_resources=lax"
    ];
  };

  # --- SYSTEM CORE ---
  networking = {
    hostName = "KAAJU";
    networkmanager.enable = true;
  };
  time.timeZone = "Asia/Kolkata";
  services.timesyncd.enable = true;

  services.asusd.enable = true;
  services.asusd.enableUserService = true;

  # --- HARDWARE & GRAPHICS (NVIDIA PRIME) ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.opentabletdriver.enable = true; # For wacom tablet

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
    settings.General.DisplayServer = "x11";
  };

  programs.silentSDDM = {
    enable = true;
    theme = "rei";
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
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };

  # --- SYSTEM PACKAGES (Only Bare Metal Survival Tools) ---
  environment.systemPackages = with pkgs; [
    brightnessctl
    cliphist
    curl
    git
    hypridle
    hyprlock
    hyprsunset
    lm_sensors
    man
    pciutils
    tree
    usbutils
    vim
    wget
    wl-clipboard
  ];

  services.logind.settings.Login = {
    # Lid events
    lidSwitch = "ignore";
    lidSwitchDocked = "ignore";
    lidSwitchExternalPower = "ignore";

    # Power button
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

  # --- STORAGE ---
  fileSystems."/home/mavn/data" = {
    device = "/dev/disk/by-uuid/acf98f97-1bad-4567-9282-03c8e1a040a0";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
      "user"
    ];
  };

  system.stateVersion = "25.11";
}
