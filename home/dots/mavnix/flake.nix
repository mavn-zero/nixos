{
  description = "Mavn's Dynamic island";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    packages.${system}.default = pkgs.stdenv.mkDerivation {
      pname = "mavnix";
      version = "0.1.0";
      src = ./.;

      nativeBuildInputs = with pkgs; [cmake pkg-config qt6Packages.wrapQtAppsHook python3];

      buildInputs = with pkgs; [
        quickshell
        qt6.qtbase
        qt6.qtdeclarative
        qt6.qtwayland
        qt6.qt5compat
        qt6.qtsvg
        qt6.qtmultimedia
        upower
        swaynotificationcenter
        libnotify
        systemd
      ];

      # Tell CMake NOT to bake temporary sandbox paths into the binaries
      cmakeFlags = ["-DCMAKE_SKIP_BUILD_RPATH=ON"];

      # Delete any pre-compiled build folder copied from your local machine
      preConfigure = ''
        rm -rf build
      '';

      # Tell Nix's strict security checker to ignore temporary path warnings
      noAuditTmpdir = true;

      installPhase = ''
        mkdir -p $out/bin $out/opt/mavnix/build

        # 1. Copy source files (like shell.qml) from the parent directory
        cp -r ../* $out/opt/mavnix/

        # Clean up the nested build folder we just accidentally copied from the parent
        rm -rf $out/opt/mavnix/build
        mkdir -p $out/opt/mavnix/build

        # 2. Copy the fresh compiled C++ binaries
        cp -r * $out/opt/mavnix/build/

        # 3. Automatically find the lyricsmpris binary and make it executable
        LYRICS_BIN=$(find . -type f -name "lyricsmpris" ! -name "*.o" ! -name "*.d" ! -name "*.txt" | head -n 1)
        if [ -n "$LYRICS_BIN" ]; then
          cp "$LYRICS_BIN" $out/opt/mavnix/build/lyricsmpris_bin
          chmod +x $out/opt/mavnix/build/lyricsmpris_bin
        fi

        cat > $out/bin/mavnix <<EOF
        #!/bin/sh
        export PATH="$out/bin:${pkgs.swaynotificationcenter}/bin:${pkgs.upower}/bin:${pkgs.libnotify}/bin:\$PATH"
        export QML2_IMPORT_PATH="$out/opt/mavnix/build:${pkgs.qt6.qt5compat}/lib/qt-6/qml:${pkgs.qt6.qtsvg}/lib/qt-6/qml:${pkgs.qt6.qtdeclarative}/lib/qt-6/qml:${pkgs.qt6.qtmultimedia}/lib/qt-6/qml"
        export LD_LIBRARY_PATH="$out/opt/mavnix/build:\$LD_LIBRARY_PATH"
        export QUICKSHELL_LYRICS_BACKEND="$out/opt/mavnix/build/lyricsmpris_bin"
        export QT_QPA_PLATFORM=wayland

        # If 'ipc' is passed, route to Quickshell's IPC handler; otherwise boot the island
        if [ "\$1" = "ipc" ]; then
          shift
          exec ${pkgs.quickshell}/bin/qs ipc "\$@"
        else
          exec ${pkgs.quickshell}/bin/qs -p $out/opt/mavnix/shell.qml "\$@"
        fi
        EOF

        chmod +x $out/bin/mavnix
      '';
    };

    devShells.${system}.default = pkgs.mkShell {
      inputsFrom = [self.packages.${system}.default];
      packages = with pkgs; [clang-tools gdb];
      shellHook = ''
        export QML_IMPORT_PATH="$PWD/build:${pkgs.qt6.qt5compat}/lib/qt-6/qml:${pkgs.qt6.qtsvg}/lib/qt-6/qml:${pkgs.qt6.qtdeclarative}/lib/qt-6/qml:${pkgs.qt6.qtmultimedia}/lib/qt-6/qml"
        export QML2_IMPORT_PATH="$QML_IMPORT_PATH"
        export PATH="$PWD/build:$PATH"
        export QT_QPA_PLATFORM=wayland
        echo "Mavnix dev environment loaded. Happy hacking!"
      '';
    };
  };
}
