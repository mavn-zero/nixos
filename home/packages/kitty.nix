{ pkgs, ... }:

{
  programs.kitty = {
    enable = true;

    settings = {
      font_family = "0xProto Nerd Font";
      font_size = "10.8";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";

      # Uncomment these if 0.4 opacity makes the text too hard to read:
      text_gamma_adjustment = "1.7";
      text_contrast = 30;

      cursor_trail = 1;
      cursor_trail_start_threshold = 0;
      cursor_trail_decay = "0.1 0.1";
      cursor_blink_interval = 0;

      window_padding_width = 5;
      confirm_os_window_close = 0;

      allow_remote_control = "yes";
      listen_on = "unix:@kitty";
      dynamic_background_opacity = "yes";

      repaint_delay = 8;
      input_delay = 1;
      sync_to_monitor = "yes";
    };

    keybindings = {
      # Delete word behind
      "ctrl+backspace" = "send_text all \\x17";
    };

    extraConfig = ''
      # 1. Dynamic colors from Colorshell/Pywal (Loads first)
      include ~/.cache/wal/colors-kitty.conf

      # 2. Transparency Override (Forces 0.4 opacity AFTER the include)
      background_opacity 0.4

      # 3. Copy last output and notify
      map ctrl+shift+g combine : launch --stdin-source=@last_cmd_output --type=clipboard : launch --type=background sh -c "notify-send 'Kitty' 'Last output captured! 󰆏' --icon=terminal -t 2000"
    '';
  };
}
