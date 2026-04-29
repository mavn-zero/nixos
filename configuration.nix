{ config, lib, pkgs, inputs, ... }:

{
  imports = [ ./hardware-configuration.nix ./nvim.nix ./zsh.nix ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://cache.nixos.org"
      "https://ags.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ags.cachix.org-1:naBytBUIl9BPCYpMshT6O7Ww19D+MD6vDskq7Wnt16g="
    ];
  };

  # --- CORE SYSTEM ---
  nixpkgs.config.allowUnfree = true;
  # (Removed experimental-features from here since they are in nix.settings above now)
  
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Force Nvidia modesetting early in the boot process
  boot.kernelParams = [ "nvidia-drm.modeset=1" ];

  networking.hostName = "KAAJU";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Kolkata";
  services.timesyncd.enable = true;

  # --- HARDWARE & GRAPHICS ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Tell the system to use the Nvidia driver
  services.xserver.videoDrivers = ["nvidia"];
  
  hardware.nvidia = {
    modesetting.enable = true;
    open = false; 
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    
    # Hybrid Graphics (Prime) setup for your Vivobook
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # --- HYPRLAND & DISPLAY MANAGER ---
  # Enabling xserver satisfies the NixOS assertion for SDDM
  services.xserver.enable = true; 

services.displayManager.sddm = {
    enable = true;
    # If Wayland-SDDM is black, we use X11 for the login screen.
    # It will still launch your Hyprland Wayland session perfectly.
    wayland.enable = false; 
    
    # This ensures it uses the correct screen/driver
    settings = {
      General = {
        DisplayServer = "x11"; # More stable for hybrid laptop login screens
      };
    };
  };

  # Touchpad support for your Asus laptop
  services.libinput.enable = true;

  # --- SESSION VARIABLES (The Nvidia & Wayland Fixes) ---
  environment.sessionVariables = {
    # FIX: Makes the cursor visible on Nvidia
    WLR_NO_HARDWARE_CURSORS = "1";
    # Force Electron apps (like Zen Browser) to use Wayland
    NIXOS_OZONE_WL = "1";
    # Nvidia specific rendering variables
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };

  # --- USER SETUP ---
  users.users.mavn = {
    isNormalUser = true; 
    description = "Mavn";
    shell = pkgs.zsh;
    # video and render groups help with hardware acceleration permissions
    extraGroups = [ "networkmanager" "wheel" "video" "render" ]; 
    group = "mavn"; 
  };
  users.groups.mavn = {};

  # --- SOUND (PIPEWIRE) ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # --- BLUETOOTH ---
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # --- SYSTEM PACKAGES ---
  programs.starship.enable = true;

  environment.systemPackages = with pkgs; [
    # Basic Essentials
    btop fastfetch ghostty git yazi zoxide fzf libnotify tree
    
    # Hyprland / Wayland Utilities
    grim       # Screenshot
    slurp      # Area selection
    swappy     # Photo editor
    wl-clipboard 
    pamixer    # Audio control
    playerctl  # Media control
    brightnessctl
  ];

  # --- STORAGE ---
  fileSystems."/home/mavn/data" = {
    device = "/dev/disk/by-uuid/acf98f97-1bad-4567-9282-03c8e1a040a0";
    fsType = "ext4";
    options = [ "defaults" "nofail" "user" ]; 
  };

  system.stateVersion = "25.11"; 
}
