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
    programs.kitty = {
      enable = true;

      settings = {
        # Appearance
        font_family = "Noto Sans Mono";
        font_size = 14;
        bold_font = "auto";
        italic_font = "auto";
        bold_italic_font = "auto";

        text_gamma_adjustment = "1.7";
        text_contrast = 30;

        cursor_trail = 1;
        cursor_trail_start_threshold = 0;
        cursor_trail_decay = "0.1 0.1";
        cursor_blink_interval = 0;

        window_padding_width = 8;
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
        "ctrl+shift+y" = "kitten hints --type hash --program @";

        # Splits & Layouts (Vim-style)
        "ctrl+shift+enter" = "new_window_with_cwd";
        "ctrl+shift+\\" = "launch --location=vsplit --cwd=current";
        "ctrl+shift+-" = "launch --location=hsplit --cwd=current";
        "ctrl+shift+z" = "toggle_layout stack"; # Zoom current pane (like tmux prefix+z)
        "ctrl+shift+space" = "next_layout";

        # Navigate panes (hjkl)
        "ctrl+shift+h" = "neighboring_window left";
        "ctrl+shift+j" = "neighboring_window down";
        "ctrl+shift+k" = "neighboring_window up";
        "ctrl+shift+l" = "neighboring_window right";

        # Move panes (Ctrl+Alt+hjkl)
        "ctrl+alt+h" = "move_window left";
        "ctrl+alt+j" = "move_window down";
        "ctrl+alt+k" = "move_window up";
        "ctrl+alt+l" = "move_window right";

        # Resize panes (Alt+Shift+hjkl)
        "alt+shift+h" = "resize_window narrower 3";
        "alt+shift+j" = "resize_window shorter 3";
        "alt+shift+k" = "resize_window taller 3";
        "alt+shift+l" = "resize_window wider 3";

        # Tabs (keeps your current working directory)
        "ctrl+shift+t" = "new_tab_with_cwd";
        "ctrl+shift+]" = "next_tab";
        "ctrl+shift+[" = "previous_tab";

        # Scrollback & Broadcast
        "ctrl+shift+s" = "show_scrollback";
        "ctrl+shift+b" = "kitten broadcast";
      };

      extraConfig = ''
        # Explicit Nerd Font symbol fallback for unpatched fonts
        symbol_map U+e000-U+e00a,U+ea60-U+ebeb,U+e0a0-U+e0c8,U+e0ca,U+e0cc-U+e0d7,U+e200-U+e2a9,U+e300-U+e3e3,U+e5fa-U+e6b7,U+e700-U+e8ef,U+ed00-U+efc1,U+f000-U+f2ff,U+f000-U+f2e0,U+f300-U+f381,U+f400-U+f533,U+f0001-U+f1af0 Symbols Nerd Font Mono

        include ~/.cache/matugen/colors-kitty.conf

        background_opacity 0.4
        tab_bar_background none

        # Copy last output and notify
        map ctrl+shift+g combine : launch --stdin-source=@last_cmd_output --type=clipboard : launch --type=background sh -c "notify-send 'Kitty' 'Last output captured! 󰆏' --icon=terminal -t 2000"
      '';
    };
  };
}
