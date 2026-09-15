{config, ...}: {
  # Asus laptop daemon
  services.asusd.enable = true;

  # NVIDIA Prime & Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.thermald.enable = true;
  services.upower.enable = true;
  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandlePowerKey = "suspend";
    LidSwitchIgnoreInhibit = "no";
  };

  # Secret Services
  services.gnome.gnome-keyring.enable = true;
  programs.seahorse.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  # hard drive
  fileSystems."/home/mavn/data" = {
    device = "/dev/disk/by-uuid/acf98f97-1bad-4567-9282-03c8e1a040a0";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
      "noatime"
      "user"
      "exec"
    ];
  };
}
