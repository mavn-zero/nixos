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
    programs.nvf = {
      enable = true;
      settings = {
        vim = {
          lazy.enable = true;

          lsp = {
            enable = true;
            formatOnSave = true;
            trouble.enable = true; # lists all the troubles with :Trouble
            lspkind.enable = true;
            lspsaga = {
              enable = true;
              setupOpts = {
                lightbulb = {
                  enable = false;
                };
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
              # Can only be enabled if lsp.enable = false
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
            name = "catppuccin"; # "base16", "catppuccin", "dracula", "everforest", "github", "gruber-darker", "gruvbox", "mellow", "mini-base16", "nord", "onedark", "oxocarbon", "rose-pine", "solarized", "solarized-osaka", "tokyonight"
            style = "mocha";
            transparent = true;
          };

          autopairs.nvim-autopairs.enable = true; # Automatically closes brackets and more

          keymaps = [
            {
              mode = "i";
              key = "jj";
              action = "<Esc>";
              desc = "Escape";
            }
            {
              mode = "n";
              key = "<leader>do";
              action = "<cmd>DocsViewToggle<CR>";
              desc = "Toggle Docs View";
            }
            {
              mode = "n";
              key = "<leader>td";
              action = "<cmd>lua vim.diagnostic.enable(not vim.diagnostic.is_enabled())<CR>";
              desc = "Toggle Diagnostics";
            }
            {
              mode = "n";
              key = "<C-a>";
              action = "ggVG";
              desc = "Select All";
            }
            # navigate buffers
            {
              mode = "n";
              key = "<S-h>";
              action = "<cmd>BufferLineCyclePrev<CR>";
              desc = "Previous Tab";
            }
            {
              mode = "n";
              key = "<S-l>";
              action = "<cmd>BufferLineCycleNext<CR>";
              desc = "Next Tab";
            }
            {
              mode = "n";
              key = "<leader>bd";
              action = "<cmd>bdelete<CR>";
              desc = "Close Current Buffer";
            }
            # Telescope
            {
              mode = "n";
              key = "<leader>ff";
              action = "<cmd>Telescope find_files<CR>";
              desc = "Find Files";
              silent = true;
            }
            {
              mode = "n";
              key = "<leader>fg";
              action = "<cmd>Telescope live_grep<CR>";
              desc = "Live Grep (Search Text)";
              silent = true;
            }
            {
              mode = "n";
              key = "<leader>ft";
              action = "<cmd>TodoTelescope<CR>";
              desc = "Find TODOs";
              silent = true;
            }
            # Window
            {
              mode = "n";
              key = "<Tab>";
              action = "<C-w>w";
              desc = "Next Split Window";
            }
            {
              mode = "n";
              key = "<S-Tab>";
              action = "<C-w>W";
              desc = "Previous Split Window";
            }
            {
              mode = "n";
              key = "<C-j>";
              action = "<C-w>j";
              desc = "Focus Down Split";
            }
            {
              mode = "n";
              key = "<C-k>";
              action = "<C-w>k";
              desc = "Focus Up Split";
            }
            {
              mode = "n";
              key = "<C-l>";
              action = "<C-w>l";
              desc = "Focus Right Split";
            }
            {
              mode = "n";
              key = "<leader>e";
              action = "<cmd>Neotree toggle<CR>";
              desc = "Toggle Explorer";
            }
            {
              mode = "n";
              key = "<leader>nd";
              action = "<cmd>Noice dismiss<CR>";
              desc = "Dismiss Notifications";
            }
            {
              mode = "n";
              key = "<leader>nh";
              action = "<cmd>Noice history<CR>";
              desc = "Notification History";
            }
            {
              mode = "n";
              key = "<leader>cd";
              action = "<cmd>lua vim.diagnostic.open_float()<CR>";
              desc = "Line Diagnostics";
            }
            {
              mode = "n";
              key = "[d";
              action = "<cmd>lua vim.diagnostic.goto_prev()<CR>";
              desc = "Prev Diagnostic";
            }
            {
              mode = "n";
              key = "]d";
              action = "<cmd>lua vim.diagnostic.goto_next()<CR>";
              desc = "Next Diagnostic";
            }
            # Lspsaga
            {
              mode = "n";
              key = "K";
              action = "<cmd>Lspsaga hover_doc<CR>";
              desc = "Hover Documentation";
              silent = true;
            }
            {
              mode = "n";
              key = "<leader>rn";
              action = "<cmd>Lspsaga rename<CR>";
              desc = "Rename Variable";
              silent = true;
            }
            {
              mode = "n";
              key = "<leader>ca";
              action = "<cmd>Lspsaga code_action<CR>";
              desc = "Code Actions";
              silent = true;
            }
            {
              mode = "n";
              key = "<leader>xx";
              action = "<cmd>Trouble diagnostics toggle<CR>";
              desc = "Toggle Trouble (Errors)";
              silent = true;
            }
            # Terminal Binds
            {
              mode = "n";
              key = "<leader>tt";
              action = "<cmd>ToggleTerm direction=horizontal<CR>";
              desc = "Toggle Bottom Terminal";
            }
            {
              mode = "n";
              key = "<leader>tf";
              action = "<cmd>ToggleTerm direction=float<CR>";
              desc = "Toggle Floating Terminal";
            }
            {
              # Required: Lets you press Esc twice to leave terminal insert mode
              mode = "t";
              key = "jj";
              action = "<C-\\><C-n>";
              desc = "Exit Terminal Mode";
            }
          ];

          options = {
            shiftwidth = 2; # Size of an indent
            tabstop = 2; # Number of spaces a <Tab> counts for
            expandtab = true; # Use spaces instead of tabs
            smartindent = true; # Auto-indent new lines
            number = true; # Line numbers
            relativenumber = true; # Relative line numbers
            foldmethod = "expr";
            foldexpr = "v:lua.vim.treesitter.foldexpr()";
            foldlevel = 99;
            foldlevelstart = 99;
            undofile = true;
            undolevels = 10000;
            wrap = false;
          };

          statusline.lualine.enable = true;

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

          tabline.nvimBufferline = {
            enable = true;
            setupOpts = {
              options = {
                always_show_bufferline = false;
              };
            };
          };

          dashboard = {
            # Home screen for Nvim
            dashboard-nvim.enable = false;
            alpha.enable = true;
          };

          projects = {
            # Makes fzf search the whole git dir instead of pwd
            project-nvim.enable = true;
          };

          binds = {
            whichKey.enable = true;
          };

          notify = {
            nvim-notify.enable = true;
          };

          telescope.enable = true;

          git.enable = false;

          autocomplete.blink-cmp.enable = true;

          visuals = {
            nvim-web-devicons.enable = true;
            nvim-cursorline.enable = true;
            cinnamon-nvim.enable = true;
            fidget-nvim.enable = true;
            rainbow-delimiters.enable = true;
            highlight-undo.enable = true;
            indent-blankline.enable = true;
          };

          utility = {
            surround.enable = true;
            motion.leap.enable = true;
          };

          notes = {
            todo-comments.enable = true;
          };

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
          extraPackages = with pkgs; [texlive.combined.scheme-full];
        };
      };
    };
  };
}
