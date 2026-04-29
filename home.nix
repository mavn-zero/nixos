{ pkgs, lib, inputs, ... }:

{
  home.username = "mavn";
  home.homeDirectory = "/home/mavn";
  home.stateVersion = "25.11"; 

  # --- CURSOR CONFIG ---
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = "GoogleDot-Blue"; 
    size = 24;
    package = pkgs.stdenv.mkDerivation {
      name = "GoogleDot-Blue";
      src = ./themes/cursors/GoogleDot-Blue; 
      installPhase = ''
        mkdir -p $out/share/icons/GoogleDot-Blue
        cp -r . $out/share/icons/GoogleDot-Blue
      '';
    };
  };

  # --- GIT CONFIG ---
  programs.git = {
    enable = true;
    userName = "Mavn";
    userEmail = "mavn.arc@gmail.com";
    extraConfig = {
      init.defaultBranch = "main";
      core.whitespace = "fix,-indent-with-non-tab,trailing-space,cr-at-eol";
    };
  };

  # --- YAZI CONFIG ---
  programs.yazi = {
    enable = true;
    # enableBashIntegration = true; # Optional: auto-cd on quit
    enableZshIntegration = true;

    plugins = {
      recycle-bin = pkgs.fetchFromGitHub {
        owner = "uhs-robert";
        repo = "recycle-bin.yazi";
        rev = "main"; 
        sha256 = "sha256-n6V/DTo5uT8Xk+5n3rS8r8R3S+B3R0T8S+B3R0T8S+B="; # Replace with actual hash
      };
    };

    keymap = {
      manager.prepend_keymap = [
        {
          on = [ "R" ];
          run = "plugin recycle-bin";
          desc = "Open Recycle Bin";
        }
      ];
    };
  };

  # --- GHOSTTY CONFIG ---
  programs.ghostty = {
    enable = true;
  };

  # --- PACKAGES ---
  home.packages = with pkgs; [
    # Dev Tools
    clang 
    gnumake 
    cmake 
    python3
    android-tools
    
    # UI & Terminal Essentials
    eza      
    ripgrep  
    lazygit  
    fzf      
    trash-cli # Required dependency for the recycle-bin plugin Yazi
    
    # Apps
    mpv 
    imv 
    ani-cli 
    blender
    yt-dlp
    zathura 
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    # Shell & Theme
    inputs.colorshell.packages.${pkgs.system}.default
    pywal16            
    awww                
    brightnessctl      
    pamixer            
    inotify-tools      
  ];

  programs.home-manager.enable = true;
}
