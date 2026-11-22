{pkgs, ...}: let
  cursorName = "GoogleDot-White";
  cursorSize = 24;
in {
  home.sessionVariables = {
    XCURSOR_THEME = cursorName;
    XCURSOR_SIZE = toString cursorSize;
    XDG_DATA_DIRS = "$GDK_PIXBUF_MODULE_FILE:$XDG_DATA_DIRS";
  };

  home.pointerCursor = {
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
