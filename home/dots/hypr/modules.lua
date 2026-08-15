--Monitors
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1",
})

--Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd("awww-daemon && swaync &")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("nix run /home/mavn/nixos/home/dots/mavnix")
end)

-- Environment
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
