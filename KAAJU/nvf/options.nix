{pkgs}: {
  globals = {
    # Stop the built-in ftplugins from overriding ]] and [[
    no_rust_maps = true;
    no_python_maps = true;

    vimtex_view_method = "zathura_simple";
    vimtex_compiler_method = "latexmk";
    vimtex_quickfix_mode = 0;
    vimtex_compiler_latexmk = {
      aux_dir = "build";
      out_dir = "build";
      continuous = 1;
      options = [
        "-pdf"
        "-interaction=nonstopmode"
        "-synctex=1"
      ];
    };
  };

  startPlugins = [
    pkgs.vimPlugins.mini-base16
    pkgs.vimPlugins.vimtex
  ];

  clipboard = {
    enable = true;
    registers = "unnamedplus";
    providers.wl-copy.enable = true;
  };

  theme.enable = false;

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

  additionalRuntimePaths = [./.];
  luaConfigPost = ''
    require("theme")
    require("autocmds")
    require("buffers")
    require("run")
    require("breadcrumbs")
    require("cheatsheet")
  '';

  extraPackages = with pkgs; [
    (texliveSmall.withPackages (ps: [ps.latexmk])) # vimtex compiles with latexmk
    rust-analyzer
  ];
}
