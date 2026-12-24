let
  nmap = key: action: desc: {
    mode = "n";
    silent = true;
    inherit key action desc;
  };
  vmap = key: action: desc: {
    mode = "x";
    silent = true;
    inherit key action desc;
  };
in {
  keymaps = [
    # Insert / Terminal
    {
      mode = "i";
      key = "kj";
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
    {
      mode = "n";
      key = "q";
      lua = true;
      expr = true;
      silent = true;
      desc = "Clear Search Highlight or Record Macro";
      action = ''
        function()
          if vim.fn.reg_recording() == "" and vim.v.hlsearch == 1 then
            return "<cmd>nohlsearch<CR>"
          end
          return "q"
        end
      '';
    }
    (nmap "<leader>a" "ggVG" "Select All")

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
      silent = false;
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

    # LSP & Diagnostics
    (nmap "<leader>cm" "<cmd>RenderMarkdown toggle<CR>" "Toggle Markdown Render")
    (nmap "gd" "<cmd>Telescope lsp_definitions<CR>" "Go to Definition")
    (nmap "]t" "<cmd>lua require('todo-comments').jump_next()<CR>" "Next TODO")
    (nmap "[t" "<cmd>lua require('todo-comments').jump_prev()<CR>" "Prev TODO")
    (nmap "<leader>cd" "<cmd>lua vim.diagnostic.open_float()<CR>" "Line Diagnostics")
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

    # Oil & Illuminate references
    (nmap "-" "<cmd>Oil<CR>" "Open Parent Directory (Oil)")
    (nmap "]]" "<cmd>lua require('illuminate').goto_next_reference(false)<CR>" "Next Reference")
    (nmap "[[" "<cmd>lua require('illuminate').goto_prev_reference(false)<CR>" "Prev Reference")
  ];

  binds.whichKey = {
    enable = true;
    register = {
      "<leader>b" = "Buffers";
      "<leader>c" = "Code";
      "<leader>f" = "Find";
      "<leader>n" = "Notifications";
      "<leader>s" = "Search / Replace";
      "<leader>t" = "Terminal";
      "<leader>x" = "Diagnostics";
    };
  };
}
