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
        flavour = "mocha"; # Or frappe, macchiato, etc.
        integrations = {
          noice = true;
          telescope.enabled = true;
          neotree = true;
          which_key = true;
          bufferline = true;
        };
      };
    };

    # Manual highlight overrides to ensure EVERYTHING is clear
    # (Sometimes SignColumns or FoldColumns stay grey otherwise)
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

    plugins = {
      # ... (Rest of your plugins stay the same)
      noice = {
        enable = true;
        settings.presets = {
          bottom_search = true;
          command_palette = true;
          long_message_to_split = true;
        };
      };
      notify.enable = true;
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

    keymaps = [
      { mode = "i"; key = "jj"; action = "<Esc>"; }
      { mode = "n"; key = "<C-a>"; action = "ggVG"; }
      { mode = "n"; key = "<Tab>"; action = ":bnext<CR>"; }
      { mode = "n"; key = "<S-Tab>"; action = ":bprev<CR>"; }
      { mode = "n"; key = "<C-Tab>"; action = "<C-^>"; }
      { 
        mode = "n"; 
        key = "<leader>d"; 
        action = "lua vim.diagnostic.open_float()"; 
        options.desc = "Show error popup";
      }
    ];
  };
}
