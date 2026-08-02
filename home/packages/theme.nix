{ pkgs, ... }:

{
  home.sessionVariables = {
    XCURSOR_THEME = "GoogleDot-Blue";
    XCURSOR_SIZE = "24";
    XDG_DATA_DIRS = "$GDK_PIXBUF_MODULE_FILE:$XDG_DATA_DIRS";
  };

  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = "GoogleDot-Blue";
    size = 24;
    package = pkgs.stdenv.mkDerivation {
      name = "GoogleDot-Blue";
      src = ../themes/cursors/GoogleDot-Blue;
      installPhase = ''
        mkdir -p $out/share/icons/GoogleDot-Blue
        cp -r . $out/share/icons/GoogleDot-Blue
      '';
    };
  };
}
