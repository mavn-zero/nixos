{inputs, ...}: {
  imports = [
    inputs.silentSDDM.nixosModules.default
  ];

  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
  };

  programs.silentSDDM = {
    enable = true;
    theme = "rei"; # Set theme
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  services.hypridle.enable = true;

  # Environment variables related to Wayland/Hyprland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };
}
