{
  ui = {
    noice = {
      enable = true;
      setupOpts = {
        lsp.progress.enabled = false; # let fidget-nvim own LSP progress
        presets = {
          bottom_search = false;
          command_palette = true;
          long_message_to_split = true;
          lsp_doc_border = true; # rounded borders on hover/signature floats
        };
        # No nvim-notify: everything goes to the small corner view
        notify.view = "mini";
        messages = {
          view = "mini";
          view_error = "mini";
          view_warn = "mini";
        };
        routes = [
          {
            filter = {
              event = "msg_show";
              kind = "search_count";
            };
            opts = {skip = true;};
          }
        ];
      };
    };

    illuminate.enable = true;
  };

  lazy.plugins.nvim-colorizer-lua = {
    package = "nvim-colorizer-lua";
    setupModule = "colorizer";
    event = ["BufReadPre" "BufNewFile"];
    setupOpts.user_default_options = {
      mode = "virtualtext";
      virtualtext = "●";
      virtualtext_inline = "after";
    };
  };

  statusline.lualine.enable = true;
  filetree.neo-tree = {
    enable = true;
    setupOpts = {
      enable_git_status = true;
      popup_border_style = "rounded";
      window.mappings = {
        "l" = "open";
        "h" = "navigate_up";
        "<space>" = "toggle_node";
      };
    };
  };

  tabline.nvimBufferline.enable = false;

  dashboard = {
    dashboard-nvim.enable = false;
    alpha.enable = true;
  };

  visuals = {
    nvim-web-devicons.enable = true;
    nvim-cursorline.enable = false;
    cinnamon-nvim.enable = false;
    fidget-nvim.enable = true;
    rainbow-delimiters.enable = true;
    highlight-undo.enable = true;
  };
}
