{
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./kaaju.nix # More Hardware configuration
    ./packages.nix
    ./ricing.nix
    ./nvf.nix
  ];

  # --- BOOT ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages;

  # --- NIX SETTINGS ---
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # --- NETWORK ---
  networking.hostName = "KAAJU";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 2234 ];

  # --- TIME, AUDIO, BLUETOOTH, INPUT ---
  time.timeZone = "Asia/Kolkata";
  services.timesyncd.enable = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  services.libinput.enable = true;
  services.xserver.wacom.enable = true;

  services.logind.settings.Login = {
    lidSwitch = "ignore";
    lidSwitchDocked = "ignore";
    lidSwitchExternalPower = "ignore";
    HandlePowerKey = "suspend";
    LidSwitchIgnoreInhibit = "no";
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

  system.stateVersion = "25.11";
}
