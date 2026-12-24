{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.nvf.enable = lib.mkEnableOption "NVF configuration";
  };

  config = lib.mkIf config.profiles.nvf.enable {
    environment.systemPackages = [pkgs.lspmux];

    systemd.user.services.lspmux = {
      description = "Language server multiplexer";
      wantedBy = ["default.target"];
      serviceConfig = {
        ExecStart = "${pkgs.lspmux}/bin/lspmux server";
        Restart = "on-failure";
        RestartSec = 1;
      };
    };

    programs.nvf = {
      enable = true;
      settings.vim = lib.mkMerge [
        (import ./options.nix {inherit pkgs;}) # editor settings, Lua modules, packages
        (import ./keymaps.nix) # keybinds and which-key groups
        (import ./lsp.nix {inherit lib pkgs;}) # LSP, languages, diagnostics, completion
        (import ./ui.nix) # noice, lualine, neo-tree, alpha, visuals
        (import ./plugins.nix) # editing, navigation, terminal
      ];
    };
  };
}
