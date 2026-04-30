{ config, lib, pkgs, inputs, ... }:

{
  imports = [ ./hardware-configuration.nix ./nvim.nix ./zsh.nix ];

  # --- NIX SETTINGS ---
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
  nixpkgs.config.allowUnfree = true;

  # --- BOOT & KERNEL ---
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [ "nvidia-drm.modeset=1" ]; # Force Nvidia modesetting early
  };

  # --- SYSTEM CORE ---
  networking = {
    hostName = "KAAJU";
    networkmanager.enable = true;
  };
  time.timeZone = "Asia/Kolkata";
  services.timesyncd.enable = true;

  # --- HARDWARE & GRAPHICS (NVIDIA PRIME) ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  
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

  # --- DISPLAY MANAGER & HYPRLAND ---
  services.xserver.enable = true; 
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false; # X11 is more stable for hybrid laptop login screens
    settings.General.DisplayServer = "x11";
  };
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # --- INPUT & BLUETOOTH ---
  services.libinput.enable = true; # Asus Touchpad support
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
  users.users.mavn = {
    isNormalUser = true; 
    description = "Mavn";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "video" "render" ]; 
  };

  # --- ENVIRONMENT VARIABLES ---
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";       # Nvidia cursor fix
    NIXOS_OZONE_WL = "1";                # Force Electron apps to Wayland
    WLR_RENDERER_ALLOW_SOFTWARE = "1";   # Fallback rendering
  };

  # --- SYSTEM PACKAGES ---
  programs.starship.enable = true;
  
  environment.systemPackages = with pkgs; [
    # Basic Utilities
    btop fastfetch ghostty git yazi zoxide fzf libnotify tree
    
    # Hyprland Ecosystem
    grim slurp swappy wl-clipboard
    hyprpaper cliphist hypridle hyprsunset
    pamixer playerctl brightnessctl
  ];

  # --- FONTS ---
  fonts = {
    packages = with pkgs; [
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      cantarell-fonts
      noto-fonts
    ];
    fontconfig.defaultFonts = {
      sansSerif = [ "Cantarell" "Noto Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };

  # --- STORAGE ---
  fileSystems."/home/mavn/data" = {
    device = "/dev/disk/by-uuid/acf98f97-1bad-4567-9282-03c8e1a040a0";
    fsType = "ext4";
    options = [ "defaults" "nofail" "user" ]; 
  };

  system.stateVersion = "25.11"; 
}
