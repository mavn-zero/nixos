{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    globals.mapleader = " ";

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

    extraPackages = with pkgs; [
      nodePackages.prettier
      nodePackages.typescript
      nodePackages.typescript-language-server
      black
      nixfmt-rfc-style
      imagemagick
      ripgrep
      fd
    ];

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        transparent_background = true;
        flavour = "mocha";
        integrations = {
          noice = true;
          telescope = true;
          neotree = true;
          which_key = true;
          bufferline = true;
          mini = true;
        };
      };
    };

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
        settings = {
          background_colour = "#000000";
        };
      };

      lualine.enable = true;
      bufferline = {
        enable = true;
        settings.options.always_show_bufferline = false;
      };

      neo-tree = {
        enable = true;
        settings = {
          closeIfLastWindow = true;
          window = {
            position = "left";
            width = 30;
          };
        };
      };

      telescope.enable = true;
      treesitter.enable = true;
      which-key.enable = true;

      mini = {
        enable = true;
        modules.icons = { };
        mockDevIcons = true;
      };

      render-markdown = {
        enable = true;
        settings = {
          file_types = [
            "markdown"
            "norg"
            "rmd"
            "org"
          ];
          code = {
            sign = false;
            width = "block";
            right_pad = 1;
          };
          heading = {
            sign = false;
            icons = [
              "󰲡 "
              "󰲣 "
              "󰲥 "
              "󰲧 "
              "󰲩 "
              "󰲫 "
            ];
          };
        };
      };

      image = {
        enable = true;
        settings = {
          backend = "kitty";
          max_width = 100;
          max_height = 12;
          max_height_window_percentage = 50;
          window_overlap_clear_enabled = true;
          integrations = {
            markdown = {
              enabled = true;
            };
          };
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          notify_on_error = true;
          format_on_save = {
            lsp_format = "fallback";
            timeout_ms = 500;
          };
          formatters_by_ft = {
            javascript = [ "prettier" ];
            typescript = [ "prettier" ];
            javascriptreact = [ "prettier" ];
            typescriptreact = [ "prettier" ];
            css = [ "prettier" ];
            html = [ "prettier" ];
            json = [ "prettier" ];
            yaml = [ "prettier" ];
            markdown = [ "prettier" ];
            python = [ "black" ];
            nix = [ "nixfmt" ];
            c = [ "clang-format" ];
            cpp = [ "clang-format" ];
          };
        };
      };

      lsp = {
        enable = true;
        servers = {
          clangd.enable = true;
          pyright.enable = true;
          ts_ls.enable = true;
          nixd = {
            enable = true;
            settings.formatting.command = [ "true" ];
          };
        };
      };
    };

    keymaps = [
      # Escape Insert Mode
      {
        mode = "i";
        key = "jj";
        action = "<Esc>";
        options.desc = "Escape";
      }
      {
        mode = "n";
        key = "<C-a>";
        action = "ggVG";
        options.desc = "Select All";
      }

      {
        mode = "n";
        key = "<leader><space>";
        action = "<cmd>Telescope find_files<CR>";
        options.desc = "Find Files (Root)";
      }
      {
        mode = "n";
        key = "<leader>/";
        action = "<cmd>Telescope live_grep<CR>";
        options.desc = "Grep (Search inside files)";
      }
      {
        mode = "n";
        key = "<leader>,";
        action = "<cmd>Telescope buffers<CR>";
        options.desc = "Switch Buffers";
      }
      {
        mode = "n";
        key = "<leader>:";
        action = "<cmd>Telescope command_history<CR>";
        options.desc = "Command History";
      }
      {
        mode = "n";
        key = "<leader>sk";
        action = "<cmd>Telescope keymaps<CR>";
        options.desc = "Search Keymaps";
      }

      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>lua require('neo-tree.command').execute({ toggle = true, dir = vim.uv.cwd() })<CR>";
        options.desc = "Explorer NeoTree";
      }

      {
        mode = "n";
        key = "<S-h>";
        action = "<cmd>bprev<CR>";
        options.desc = "Previous Buffer";
      }
      {
        mode = "n";
        key = "<S-l>";
        action = "<cmd>bnext<CR>";
        options.desc = "Next Buffer";
      }
      {
        mode = "n";
        key = "<leader>bd";
        action = "<cmd>bdelete<CR>";
        options.desc = "Delete Buffer";
      }

      {
        mode = "n";
        key = "K";
        action = "<cmd>lua vim.lsp.buf.hover()<CR>";
        options.desc = "Hover Documentation";
      }
      {
        mode = "n";
        key = "gd";
        action = "<cmd>lua vim.lsp.buf.definition()<CR>";
        options.desc = "Go to Definition";
      }
      {
        mode = "n";
        key = "<leader>ca";
        action = "<cmd>lua vim.lsp.buf.code_action()<CR>";
        options.desc = "Code Action";
      }
      {
        mode = "n";
        key = "<leader>cr";
        action = "<cmd>lua vim.lsp.buf.rename()<CR>";
        options.desc = "Rename Symbol";
      }
      {
        mode = "n";
        key = "<leader>cd";
        action = "<cmd>lua vim.diagnostic.open_float()<CR>";
        options.desc = "Line Diagnostics";
      }
      {
        mode = "n";
        key = "[d";
        action = "<cmd>lua vim.diagnostic.goto_prev()<CR>";
        options.desc = "Prev Diagnostic";
      }
      {
        mode = "n";
        key = "]d";
        action = "<cmd>lua vim.diagnostic.goto_next()<CR>";
        options.desc = "Next Diagnostic";
      }
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>lua require('conform').format()<CR>";
        options.desc = "Format Document";
      }

      {
        mode = "n";
        key = "<leader>w|";
        action = "<C-w>v";
        options.desc = "Split Window Right";
      }
      {
        mode = "n";
        key = "<leader>w-";
        action = "<C-w>s";
        options.desc = "Split Window Below";
      }
      {
        mode = "n";
        key = "<leader>wd";
        action = "<C-w>c";
        options.desc = "Close Window";
      }
      {
        mode = "n";
        key = "<C-h>";
        action = "<C-w>h";
        options.desc = "Go to Left Window";
      }
      {
        mode = "n";
        key = "<C-j>";
        action = "<C-w>j";
        options.desc = "Go to Lower Window";
      }
      {
        mode = "n";
        key = "<C-k>";
        action = "<C-w>k";
        options.desc = "Go to Upper Window";
      }
      {
        mode = "n";
        key = "<C-l>";
        action = "<C-w>l";
        options.desc = "Go to Right Window";
      }
    ];
  };
}
