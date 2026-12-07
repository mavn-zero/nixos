{pkgs, ...}: let
  cursorName = "MavnArc";
  cursorSize = 24;
in {
  home.sessionVariables = {
    XCURSOR_THEME = cursorName;
    XCURSOR_SIZE = toString cursorSize;
    XDG_DATA_DIRS = "$GDK_PIXBUF_MODULE_FILE:$XDG_DATA_DIRS";
  };

  gtk = {
    enable = true;
    theme.name = "adw-gtk3-dark";
    gtk4.theme = null;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    name = cursorName;
    size = cursorSize;
    package = pkgs.stdenv.mkDerivation {
      name = cursorName;
      src = ../themes/cursors/${cursorName};
      installPhase = ''
        mkdir -p $out/share/icons/${cursorName}
        cp -r . $out/share/icons/${cursorName}
      '';
    };
  };
}
