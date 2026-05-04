{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    globals.mapleader = " ";

    # --- SETTINGS ---
    opts = {
      number = true;
      relativenumber = true;
      shiftwidth = 2;
      tabstop = 2;
      smartindent = true;
      expandtab = true;
      termguicolors = true;
      timeoutlen = 300; 
    };

    # --- THEME & TRANSPARENCY ---
    colorschemes.catppuccin = {
      enable = true;
      settings = {
        # This is the magic button for Ghostty transparency
        transparent_background = true; 
        flavour = "mocha"; 
        integrations = {
          noice = true;
          # FIX: Changed 'telescope.enabled = true' to just 'telescope = true' 
          # to prevent Nix syntax evaluation errors on older channels.
          telescope = true;
          neotree = true;
          which_key = true;
          bufferline = true;
        };
      };
    };

    # Manual highlight overrides
    extraConfigLua = ''
      vim.api.nvim_set_hl(0, "Normal", { bg = "none", ctermbg = "none" })
      vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none", ctermbg = "none" })
      vim.api.nvim_set_hl(0, "LineNr", { bg = "none", ctermbg = "none" })
      vim.api.nvim_set_hl(0, "SignColumn", { bg = "none", ctermbg = "none" })
      vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none", ctermbg = "none" })
    '';

    clipboard = {
      register = "unnamedplus";
      providers.wl-copy.enable = true;
    };

    # --- PLUGINS ---
    plugins = {
      noice = {
        enable = true;
        settings.presets = {
          bottom_search = true;
          command_palette = true;
          long_message_to_split = true;
        };
      };
      
      notify = {
        enable = true;
        # FIX: Explicitly set the background color to satisfy the plugin's transparency requirement
        settings = {
          background_colour = "#000000"; 
        };
      };

      lualine.enable = true;
      bufferline = {
        enable = true;
        settings.options.always_show_bufferline = false;
      };

      neo-tree.enable = true;
      telescope.enable = true;
      treesitter.enable = true;
      web-devicons.enable = true;
      which-key.enable = true;
      
      lsp = {
        enable = true;
        servers = {
          clangd.enable = true;
          pyright.enable = true;
          nixd = {
            enable = true;
            settings.formatting.command = [ "true" ]; 
          };
        };
      };
    };

    # --- KEYMAPS ---
    keymaps = [
      { mode = "i"; key = "jj"; action = "<Esc>"; }
      { mode = "n"; key = "<C-a>"; action = "ggVG"; }
      
      # FIX: Replaced standard ':' with '<cmd>' for cleaner execution without screen flickering
      { mode = "n"; key = "<Tab>"; action = "<cmd>bnext<CR>"; }
      { mode = "n"; key = "<S-Tab>"; action = "<cmd>bprev<CR>"; }
      { mode = "n"; key = "<C-Tab>"; action = "<C-^>"; }
      { 
        mode = "n"; 
        key = "<leader>d"; 
        # FIX: Bare 'lua' commands in Normal mode just type the letters l, u, a. 
        # You must wrap it in an Ex command execution tag.
        action = "<cmd>lua vim.diagnostic.open_float()<CR>"; 
        options.desc = "Show error popup";
      }
    ];
  };
}
