{
  lazy.enable = true;
  autopairs.nvim-autopairs.enable = true;
  telescope = {
    enable = true;
    # Freeing these keys for the maps in keymaps.nix
    mappings = {
      open = null; # <leader>ft
      resume = null; # <leader>fr
      treesitter = null; # <leader>fs
    };
  };

  git = {
    enable = false;
    gitsigns.enable = false;
  };

  mini = {
    ai.enable = true;
    indentscope = {
      enable = true;
      setupOpts = {
        symbol = "│";
        options.try_as_border = true;
      };
    };
  };

  utility = {
    surround.enable = true;
    motion.leap.enable = true;
    oil-nvim = {
      enable = true;
      setupOpts = {
        view_options.show_hidden = true;
      };
    };

    snacks-nvim = {
      enable = true;
      setupOpts = {
        bigfile.enabled = true;
        quickfile.enabled = false;
        words.enabled = false; # handled by ui.illuminate
        scope.enabled = false; # handled by mini.indentscope
        indent.enabled = false;
      };
    };
  };

  notes.todo-comments.enable = true;

  terminal.toggleterm = {
    enable = true;
    lazygit.enable = true;
    setupOpts = {
      direction = "float";
      float_opts = {
        border = "curved";
        winblend = 0;
      };
    };
  };
}
