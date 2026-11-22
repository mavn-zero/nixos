{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ./cyber.nix
    ./kaaju.nix # More Hardware configuration
    ./packages.nix
    ./ricing.nix
    ./nvf.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.timeout = 0;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelParams = [
    "quiet"
    "splash"
    "rd.systemd.show_status=false"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
    "boot.shell_on_fail"
  ];
  boot.consoleLogLevel = 0;
  boot.initrd.verbose = false;
  boot.plymouth = {
    enable = true;
    theme = "breeze";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  networking.hostName = "KAAJU";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [2234];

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

  profiles.security-tools.enable = true; # Cyber Security Tools
  profiles.nvf.enable = false;

  programs.zsh.enable = true;
  users.users.mavn = {
    isNormalUser = true;
    description = "Mavn";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "wireshark"
      "video"
      "render"
    ];
  };

  system.stateVersion = "25.11";
}
