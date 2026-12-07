{
  inputs,
  lib,
  ...
}: {
  imports = [
    inputs.silentSDDM.nixosModules.default
  ];

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = lib.mkForce true;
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
  programs.hyprlock.enable = true; # sets up the PAM service

  # Environment variables related to Wayland/Hyprland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };
}
