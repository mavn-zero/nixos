--Monitors
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1",
})

--Autostart
hl.on("hyprland.start", function()
  -- hl.exec_cmd("awww-daemon")
  hl.exec_cmd(
    "sh -c 'rm -f ~/.cache/cliphist/db && wl-paste --type text --watch cliphist store & wl-paste --type image --watch cliphist store'"
  )
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("noctalia")
  hl.exec_cmd("gnome-keyring-daemon --start --component=secrets")
end)

-- Environment
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
