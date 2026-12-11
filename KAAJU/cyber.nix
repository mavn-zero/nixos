{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.security-tools.enable = lib.mkEnableOption "Enable Cyber";
  };

  config = lib.mkIf config.profiles.security-tools.enable {
    environment.systemPackages = with pkgs; [
      exiftool
      keepassxc
      nmap
      patchelf
    ];

    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };

    security.wrappers.tcpdump = {
      source = "${pkgs.tcpdump}/bin/tcpdump";
      capabilities = "cap_net_raw,cap_net_admin=eip";
      owner = "root";
      group = "root";
    };

    users.users.mavn.extraGroups = ["wireshark"];
  };
}
