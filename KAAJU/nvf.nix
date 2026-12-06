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
  vmap = key: action: desc: {
    mode = "v";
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
          globals = {
            vimtex_view_method = "zathura";
          };

          diagnostics = {
            enable = true;
            config = {
              severity_sort = true;
              update_in_insert = false;
              float.border = "rounded";
            };
          };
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

          # | catppuccin      | latte, frappe, macchiato, mocha                               |
          # | rose-pine       | main, moon, dawn                                              |
          # | tokyonight      | night, storm, day, moon                                       |
          # | kanagawa        | wave, dragon, lotus                                           |
          # | onedark         | dark, darker, cool, deep, warm, warmer                        |
          # | gruvbox         | dark, light                                                   |
          # | solarized       | dark, light                                                   |
          # | oxocarbon       | dark, light                                                   |
          # | github          | dark, dark_dimmed, dark_default, dark_high_contrast,          |
          # |                 | dark_colorblind, dark_tritanopia, light, light_default,       |
          # |                 | light_high_contrast, light_colorblind, light_tritanopia       |
          # | everforest      | hard, medium, soft                                            |
          # | nord            | none                                                          |
          # | dracula         | none                                                          |
          # | mellow          | none                                                          |
          # | gruber-darker   | none                                                          |
          # | solarized-osaka | none                                                          |
          # | base16          | none (needs vim.theme.base16-colors)                          |
          # | mini-base16     | none (needs vim.theme.base16-colors)                          |

          theme = {
            enable = true;
            name = "catppuccin";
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

            # General & QoL
            (nmap "<C-a>" "ggVG" "Select All")
            (nmap "<Esc>" "<cmd>nohlsearch<CR>" "Clear Search Highlight")
            (nmap "<leader>do" "<cmd>DocsViewToggle<CR>" "Toggle Docs View")

            # Keep cursor centered when jumping
            (nmap "<C-d>" "<C-d>zz" "Scroll Down (Centered)")
            (nmap "<C-u>" "<C-u>zz" "Scroll Up (Centered)")
            (nmap "n" "nzzzv" "Next Search Result (Centered)")
            (nmap "N" "Nzzzv" "Prev Search Result (Centered)")

            # Editing helpers
            (nmap "J" "mzJ`z" "Join Lines (Keep Cursor)")
            (nmap "<A-j>" "<cmd>m .+1<CR>==" "Move Line Down")
            (nmap "<A-k>" "<cmd>m .-2<CR>==" "Move Line Up")
            {
              mode = "n";
              key = "<leader>sr";
              action = ":%s/\\<<C-r><C-w>\\>//gI<Left><Left><Left>";
              desc = "Replace Word Under Cursor";
            }

            # Visual mode helpers
            (vmap "<" "<gv" "Indent Left (Keep Selection)")
            (vmap ">" ">gv" "Indent Right (Keep Selection)")
            (vmap "<leader>p" ''"_dP'' "Paste Without Overwriting Register")
            (vmap "J" ":m '>+1<CR>gv=gv" "Move Selection Down")
            (vmap "K" ":m '<-2<CR>gv=gv" "Move Selection Up")

            # Buffers
            (nmap "<S-h>" "<cmd>execute v:count1 . 'bprevious'<CR>" "Previous Buffer")
            (nmap "<S-l>" "<cmd>execute v:count1 . 'bnext'<CR>" "Next Buffer")
            (nmap "<leader>bb" "<cmd>e #<CR>" "Switch to Alternate Buffer")
            # <leader>bd is in nvfrice.lua

            # Lspsaga & Diagnostics
            (nmap "gd" "<cmd>Lspsaga goto_definition<CR>" "Go to Definition")
            (nmap "gr" "<cmd>Lspsaga finder<CR>" "LSP References & Definitions")
            (nmap "gp" "<cmd>Lspsaga peek_definition<CR>" "Peek Definition")
            (nmap "K" "<cmd>Lspsaga hover_doc<CR>" "Hover Documentation")
            (nmap "[d" "<cmd>Lspsaga diagnostic_jump_prev<CR>" "Prev Diagnostic")
            (nmap "]d" "<cmd>Lspsaga diagnostic_jump_next<CR>" "Next Diagnostic")
            (nmap "]t" "<cmd>lua require('todo-comments').jump_next()<CR>" "Next TODO")
            (nmap "[t" "<cmd>lua require('todo-comments').jump_prev()<CR>" "Prev TODO")
            (nmap "<leader>cd" "<cmd>lua vim.diagnostic.open_float()<CR>" "Line Diagnostics")
            (nmap "<leader>ca" "<cmd>Lspsaga code_action<CR>" "Code Actions")
            (nmap "<leader>cr" "<cmd>Lspsaga rename<CR>" "Rename Variable")
            (nmap "<leader>cf" "<cmd>lua vim.lsp.buf.format()<CR>" "Format Buffer")
            (nmap "<leader>xx" "<cmd>Trouble diagnostics toggle<CR>" "Toggle Trouble (Errors)")
            (nmap "<leader>xd" "<cmd>lua vim.diagnostic.enable(not vim.diagnostic.is_enabled())<CR>" "Toggle Diagnostics")

            # Telescope
            (nmap "<leader>ff" "<cmd>Telescope find_files<CR>" "Find Files")
            (nmap "<leader>fg" "<cmd>Telescope live_grep<CR>" "Live Grep (Search Text)")
            (nmap "<leader>fb" "<cmd>Telescope buffers<CR>" "Buffers")
            (nmap "<leader>ft" "<cmd>TodoTelescope<CR>" "Find TODOs")
            (nmap "<leader>fr" "<cmd>Telescope oldfiles<CR>" "Recent Files")
            (nmap "<leader>fh" "<cmd>Telescope help_tags<CR>" "Help Tags")
            (nmap "<leader>fs" "<cmd>Telescope lsp_document_symbols<CR>" "Document Symbols")
            (nmap "<leader>fw" "<cmd>Telescope grep_string<CR>" "Grep Word Under Cursor")
            (nmap "<leader>fk" "<cmd>Telescope keymaps<CR>" "Search Keymaps")
            (nmap "<leader>/" "<cmd>Telescope current_buffer_fuzzy_find<CR>" "Fuzzy Search Current File")

            # Windows
            (nmap "<leader>ws" "<C-w>s" "Split Horizontal")
            (nmap "<leader>wv" "<C-w>v" "Split Vertical")
            (nmap "<leader>wc" "<C-w>c" "Close Window")
            (nmap "<leader>wo" "<C-w>o" "Close Other Windows")
            (nmap "<leader>w=" "<C-w>=" "Equalize Windows")
            (nmap "<C-Up>" "<cmd>resize +2<CR>" "Increase Window Height")
            (nmap "<C-Down>" "<cmd>resize -2<CR>" "Decrease Window Height")
            (nmap "<C-Left>" "<cmd>vertical resize -2<CR>" "Decrease Window Width")
            (nmap "<C-Right>" "<cmd>vertical resize +2<CR>" "Increase Window Width")
            (nmap "<C-h>" "<C-w>h" "Focus Left Split")
            (nmap "<C-j>" "<C-w>j" "Focus Down Split")
            (nmap "<C-k>" "<C-w>k" "Focus Up Split")
            (nmap "<C-l>" "<C-w>l" "Focus Right Split")

            # Explorer & Notifications
            (nmap "<leader>e" "<cmd>Neotree toggle<CR>" "Toggle Explorer")
            (nmap "<leader>E" "<cmd>Neotree reveal<CR>" "Reveal File in Explorer")
            (nmap "<leader>nd" "<cmd>Noice dismiss<CR>" "Dismiss Notifications")
            (nmap "<leader>nh" "<cmd>Noice history<CR>" "Notification History")

            # Terminal
            (nmap "<leader>tt" "<cmd>ToggleTerm direction=horizontal<CR>" "Toggle Bottom Terminal")
            (nmap "<leader>tf" "<cmd>ToggleTerm direction=float<CR>" "Toggle Floating Terminal")
          ];

          options = {
            ignorecase = true;
            smartcase = true;
            scrolloff = 8;
            sidescrolloff = 8;
            splitright = true;
            splitbelow = true;
            signcolumn = "yes";
            updatetime = 200;
            confirm = true;
            inccommand = "split";
            pumheight = 12;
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

          binds.whichKey = {
            enable = true;
            register = {
              "<leader>b" = "Buffers";
              "<leader>c" = "Code";
              "<leader>d" = "Docs";
              "<leader>f" = "Find";
              "<leader>g" = "Git";
              "<leader>n" = "Notifications";
              "<leader>s" = "Search / Replace";
              "<leader>t" = "Terminal";
              "<leader>w" = "Windows";
              "<leader>x" = "Diagnostics";
            };
          };

          notify.nvim-notify = {
            enable = true;
            setupOpts = {
              background_colour = "#000000";
            };
          };

          telescope.enable = true;
          git.enable = false;
          autocomplete.blink-cmp = {
            enable = true;
            setupOpts.signature.enabled = true;
          };

          visuals = {
            nvim-web-devicons.enable = true;
            nvim-cursorline.enable = false;
            cinnamon-nvim.enable = false;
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
