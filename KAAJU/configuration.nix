{
  inputs,
  pkgs,
  self,
  ...
}: {
  system.nixos.tags = ["26.11-nvf-upgraded"];

  imports = [
    ./hardware-configuration.nix
    ./cyber.nix
    ./kaaju.nix # More Hardware configuration
    ./packages.nix
    ./ricing.nix
    ./nix-settings.nix
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      timeout = 0;
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [
      "quiet"
      "splash"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "boot.shell_on_fail"
    ];
    consoleLogLevel = 0;
    plymouth = {
      enable = true;
      theme = "nixos-chase-glitch";
      themePackages = [inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.plymouth-nixos-chase-glitch];
    };
  };

  networking = {
    hostName = "KAAJU";
    networkmanager.enable = true;
    firewall = {
      enable = true;
      # allowedTCPPorts = [2234]; # For Nicotine+
      interfaces."wlo1" = {
        allowedTCPPorts = [53317];
        allowedUDPPorts = [53317];
      };
    };
  };

  time.timeZone = "Asia/Kolkata";

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  services = {
    xserver.enable = true;

    timesyncd.enable = true;
    blueman.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    libinput.enable = true;
    xserver.wacom.enable = true;
  };

  profiles.security-tools.enable = true; # Cyber Security Tools
  security.rtkit.enable = true;

  users.users.mavn = {
    isNormalUser = true;
    description = "Mavn";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "gamemode"
      "wheel"
      "video"
      "render"
    ];
  };

  systemd.user.services.lspmux = {
    description = "Language server multiplexer";
    wantedBy = ["default.target"];
    serviceConfig = {
      ExecStart = "${pkgs.lspmux}/bin/lspmux server";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };

  system.configurationRevision = self.shortRev or self.dirtyShortRev or null;
  system.stateVersion = "25.11";
}
