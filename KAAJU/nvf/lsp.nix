{
  lib,
  pkgs,
}: {
  diagnostics = {
    enable = true;
    config = {
      severity_sort = true;
      update_in_insert = false;
      float.border = "rounded";
      virtual_text = false;
      virtual_lines.current_line = true;
    };
  };

  lsp = {
    enable = true;
    formatOnSave = true;
    trouble.enable = true;
    servers = {
      rust-analyzer = {
        cmd = lib.mkForce ["lspmux" "client" "--server-path" "rust-analyzer"];
        root_markers = ["Cargo.toml" "rust-project.json" ".git"];
      };
      clangd = {
        cmd = lib.mkForce ["lspmux" "client" "--server-path" "${pkgs.clang-tools}/bin/clangd"];
      };
    };
  };

  languages = {
    enableFormat = true;
    enableTreesitter = true;

    markdown = {
      enable = true;
      extensions.render-markdown-nvim = {
        enable = true;
        setupOpts = {
          anti_conceal.enabled = false;
          win_options = {
            concealcursor = {
              rendered = "nvc";
            };
          };
        };
      };
    };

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

  autocomplete.blink-cmp = {
    enable = true;
    friendly-snippets.enable = true;
    setupOpts = {
      signature = {
        enabled = true;
        window.border = "rounded";
      };
      completion = {
        menu.border = "rounded";
        documentation = {
          auto_show = true;
          window.border = "rounded";
        };
      };
    };
  };
}
