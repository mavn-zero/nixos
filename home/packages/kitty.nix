{
  config,
  lib,
  pkgs,
  ...
}: {
  options = {
    profiles.kitty.enable = lib.mkEnableOption "Kitty terminal emulator";
  };

  config = lib.mkIf config.profiles.kitty.enable {
    home.packages = with pkgs; [
      libnotify
      nerd-fonts._0xproto
    ];

    programs.kitty = {
      enable = true;

      settings = {
        # Appearance
        font_family = "0xProto Nerd Font";
        font_size = "12";
        bold_font = "auto";
        italic_font = "auto";
        bold_italic_font = "auto";

        text_gamma_adjustment = "1.7";
        text_contrast = 30;

        cursor_trail = 1;
        cursor_trail_start_threshold = 0;
        cursor_trail_decay = "0.1 0.1";
        cursor_blink_interval = 0;

        window_padding_width = 5;
        confirm_os_window_close = 0;

        # Performance
        repaint_delay = 8;
        input_delay = 1;
        sync_to_monitor = "yes";
        allow_remote_control = "yes";
        listen_on = "unix:@kitty";
        dynamic_background_opacity = "yes";

        # Tiling layouts
        enabled_layouts = "splits, stack, fat, tall, grid";
        # Neovim as the scrollback pager
        scrollback_pager = "nvim -c 'silent write! /tmp/kitty_scrollback_buffer | te cat /tmp/kitty_scrollback_buffer - ' -c 'silent! bdelete 1' -c 'setlocal nonumber nolist showtabline=0 foldcolumn=0' -c 'autocmd TermOpen * normal G'";
      };

      keybindings = {
        "ctrl+backspace" = "send_text all \\x17";

        # Kitten hints
        "ctrl+shift+e" = "kitten hints";
        "ctrl+shift+p" = "kitten hints --type path --program -";
        "ctrl+shift+y" = "kitten hints --type hash --program @"; # Yank hashes/flags

        # Multiplexing
        "ctrl+shift+enter" = "new_window_with_cwd";
        "ctrl+shift+space" = "next_layout";

        # Vim-style pane navigation
        "ctrl+shift+h" = "neighboring_window left";
        "ctrl+shift+l" = "neighboring_window right";
        "ctrl+shift+k" = "neighboring_window up";
        "ctrl+shift+j" = "neighboring_window down";

        # Other
        "ctrl+shift+s" = "show_scrollback";
        "ctrl+shift+b" = "kitten broadcast";
      };

      extraConfig = ''
        include ~/.cache/wallust/colors-kitty.conf

        background_opacity 0.4

        # 3. Copy last output and notify
        map ctrl+shift+g combine : launch --stdin-source=@last_cmd_output --type=clipboard : launch --type=background sh -c "notify-send 'Kitty' 'Last output captured! 󰆏' --icon=terminal -t 2000"
      '';
    };
  };
}
