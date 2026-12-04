{
  config,
  lib,
  pkgs,
  ...
}: let
  nmap = key: action: desc: {
    mode = "n";
    silent = true;
    inherit key action desc;
  };
in {
  options = {
    profiles.nvf.enable = lib.mkEnableOption "NVF configuration";
  };

  config = lib.mkIf config.profiles.nvf.enable {
    programs.nvf = {
      enable = true;
      settings = {
        vim = {
          lazy.enable = true;

          lsp = {
            enable = true;
            formatOnSave = true;
            trouble.enable = true;
            lspkind.enable = true;
            lspsaga = {
              enable = true;
              setupOpts = {
                lightbulb.enable = false;
                symbol_in_winbar.enable = false;
              };
            };
            nvim-docs-view.enable = true;
          };

          languages = {
            enableFormat = true;
            enableTreesitter = true;

            markdown.enable = false;
            rust = {
              enable = true;
              extensions.rustaceanvim.enable = false;
              extensions.crates-nvim.enable = true;
            };

            assembly.enable = true;
            bash.enable = true;
            clang.enable = true;
            html.enable = true;
            lua.enable = true;
            nix.enable = true;
            python.enable = true;
            qml.enable = false;
            tex.enable = true;
            typescript.enable = true;
          };

          ui = {
            noice = {
              enable = true;
              setupOpts = {
                presets = {
                  bottom_search = false;
                  command_palette = true;
                  long_message_to_split = true;
                };
              };
            };
            colorizer.enable = true;
            illuminate.enable = true;
          };

          clipboard = {
            enable = true;
            registers = "unnamedplus";
            providers.wl-copy.enable = true;
          };

          theme = {
            enable = true;
            name = "catppuccin"; #"base16", "catppuccin", "dracula", "everforest", "github", "gruber-darker", "gruvbox", "kanagawa", "mellow", "mini-base16", "nord", "onedark", "oxocarbon", "rose-pine", "solarized", "solarized-osaka", "tokyonight"
            style = "mocha";
            transparent = true;
          };

          autopairs.nvim-autopairs.enable = true;

          keymaps = [
            # Insert / Terminal
            {
              mode = "i";
              key = "jk";
              action = "<Esc>";
              desc = "Escape";
            }
            {
              mode = "t";
              key = "<Esc><Esc>";
              action = "<C-\\><C-n>";
              desc = "Exit Terminal Mode";
            }

            # General
            (nmap "<C-a>" "ggVG" "Select All")
            (nmap "<leader>do" "<cmd>DocsViewToggle<CR>" "Toggle Docs View")
            (nmap "<leader>td" "<cmd>lua vim.diagnostic.enable(not vim.diagnostic.is_enabled())<CR>" "Toggle Diagnostics")

            # Buffers
            (nmap "<S-h>" "<cmd>bprevious<CR>" "Previous Buffer")
            (nmap "<S-l>" "<cmd>bnext<CR>" "Next Buffer")
            (nmap "<leader>bd" "<cmd>bdelete<CR>" "Close Current Buffer")

            # Telescope
            (nmap "<leader>ff" "<cmd>Telescope find_files<CR>" "Find Files")
            (nmap "<leader>fg" "<cmd>Telescope live_grep<CR>" "Live Grep (Search Text)")
            (nmap "<leader>fb" "<cmd>Telescope buffers<CR>" "Buffers")
            (nmap "<leader>ft" "<cmd>TodoTelescope<CR>" "Find TODOs")

            # Windows
            (nmap "<leader>ww" "<C-w>w" "Next Split Window")
            (nmap "<leader>wW" "<C-w>W" "Previous Split Window")
            (nmap "<C-h>" "<C-w>h" "Focus Left Split")
            (nmap "<C-j>" "<C-w>j" "Focus Down Split")
            (nmap "<C-k>" "<C-w>k" "Focus Up Split")
            (nmap "<C-l>" "<C-w>l" "Focus Right Split")

            # Explorer & Notifications
            (nmap "<leader>e" "<cmd>Neotree toggle<CR>" "Toggle Explorer")
            (nmap "<leader>nd" "<cmd>Noice dismiss<CR>" "Dismiss Notifications")
            (nmap "<leader>nh" "<cmd>Noice history<CR>" "Notification History")

            # Diagnostics & Lspsaga
            (nmap "<leader>cd" "<cmd>lua vim.diagnostic.open_float()<CR>" "Line Diagnostics")
            (nmap "K" "<cmd>Lspsaga hover_doc<CR>" "Hover Documentation")
            (nmap "<leader>rn" "<cmd>Lspsaga rename<CR>" "Rename Variable")
            (nmap "<leader>ca" "<cmd>Lspsaga code_action<CR>" "Code Actions")
            (nmap "<leader>xx" "<cmd>Trouble diagnostics toggle<CR>" "Toggle Trouble (Errors)")

            # Terminal
            (nmap "<leader>tt" "<cmd>ToggleTerm direction=horizontal<CR>" "Toggle Bottom Terminal")
            (nmap "<leader>tf" "<cmd>ToggleTerm direction=float<CR>" "Toggle Floating Terminal")
          ];

          options = {
            cursorline = true;
            cursorlineopt = "number";
            fillchars = "eob: ";
            timeoutlen = 300;
            shiftwidth = 2;
            tabstop = 2;
            expandtab = true;
            smartindent = true;
            number = true;
            relativenumber = true;
            foldmethod = "expr";
            foldexpr = "v:lua.vim.treesitter.foldexpr()";
            foldlevel = 99;
            foldlevelstart = 99;
            undofile = true;
            undolevels = 10000;
            wrap = false;
          };

          statusline.lualine.enable = true;

          luaConfigPost = builtins.readFile ./nvfrice.lua;

          filetree.neo-tree = {
            enable = true;
            setupOpts = {
              enable_git_status = true;
              window.mappings = {
                "l" = "open";
                "h" = "navigate_up";
                "<space>" = "toggle_node";
              };
              filesystem.window.mappings = {
                "l" = "open";
                "h" = "navigate_up";
              };
            };
          };

          tabline.nvimBufferline.enable = false;

          dashboard = {
            dashboard-nvim.enable = false;
            alpha.enable = true;
          };

          projects.project-nvim.enable = true;
          binds.whichKey.enable = true;

          notify.nvim-notify = {
            enable = true;
            setupOpts = {
              background_colour = "#000000";
            };
          };

          telescope.enable = true;
          git.enable = false;
          autocomplete.blink-cmp.enable = true;

          visuals = {
            nvim-web-devicons.enable = true;
            nvim-cursorline.enable = false;
            cinnamon-nvim.enable = true;
            fidget-nvim.enable = true;
            rainbow-delimiters.enable = true;
            highlight-undo.enable = true;
            indent-blankline.enable = false;
          };

          utility = {
            surround.enable = true;
            motion.leap.enable = true;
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

          extraPackages = with pkgs; [texlive.combined.scheme-medium];
        };
      };
    };
  };
}
