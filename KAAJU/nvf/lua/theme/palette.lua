local Theme = require("theme.color")

local C = Theme.color

Theme.paths = {
  matugen = vim.fn.expand("~/.cache/matugen/nvim-colors.lua"),
  user_cfg = vim.fn.expand("~/.config/nvf/theme.lua"),
}

Theme.cfg = {
  preset = "harmony", -- "harmony" (multicolor wallpapers) | "mono" (single-color wallpapers)
  mood = "moon", -- "soft" | "moon" | "vivid"
  tint = 0.45, -- 0.0 (no wallpaper pull) -> 1.0 (strong wallpaper hue pull)
  overrides = {},
}

Theme.MOODS = {
  soft = { l_delta = -0.04, c_scale = 0.85 },
  moon = { l_delta = 0.00, c_scale = 1.00 },
  vivid = { l_delta = 0.03, c_scale = 1.18 },
}

function Theme.preset_names()
  return { "harmony", "mono" }
end

function Theme.is_valid_preset(name)
  for _, v in ipairs(Theme.preset_names()) do
    if v == name then
      return true
    end
  end
  return false
end

function Theme.load_user_cfg()
  if vim.fn.filereadable(Theme.paths.user_cfg) ~= 1 then
    return
  end
  local ok, user = pcall(dofile, Theme.paths.user_cfg)
  if not ok or type(user) ~= "table" then
    return
  end
  if user.preset and Theme.is_valid_preset(user.preset) then
    Theme.cfg.preset = user.preset
  end
  if user.mood and Theme.MOODS[user.mood] then
    Theme.cfg.mood = user.mood
  end
  if type(user.tint) == "number" then
    Theme.cfg.tint = math.max(0, math.min(1, user.tint))
  end
  Theme.cfg.overrides = type(user.overrides) == "table" and user.overrides or {}
end

function Theme.save_user_cfg()
  vim.fn.mkdir(vim.fn.fnamemodify(Theme.paths.user_cfg, ":h"), "p")
  local lines = {
    "-- Live nvf theme overrides (save this file to reload)",
    "return {",
    string.format("  preset = %q,", Theme.cfg.preset),
    string.format("  mood = %q,", Theme.cfg.mood),
    string.format("  tint = %.2f,", Theme.cfg.tint),
  }
  local ov = "  overrides = " .. vim.inspect(Theme.cfg.overrides or {}) .. ","
  vim.list_extend(lines, vim.split(ov, "\n"))
  table.insert(lines, "}")
  vim.fn.writefile(lines, Theme.paths.user_cfg)
end

local function preset_specs(preset, p_C, p_H, tint)
  local function clamp_c(c, lo, hi)
    return math.max(lo, math.min(hi, c))
  end
  -- weight is how far a role may lean at the default tint of 0.45
  local function lean(h, weight)
    return C.harmonize_hue(h, p_H, p_C, weight * tint / 0.45)
  end

  if preset == "mono" then
    -- chroma; errors, warnings and additions keep a recognisable hue
    local c = clamp_c(p_C, 0.060, 0.120)
    local function near(offset)
      return (p_H + offset) % 360
    end
    return {
      iris = { 0.76, c * 1.20, p_H },
      pine = { 0.85, c * 0.85, near(-30) },
      sky = { 0.73, c * 0.90, near(-50) },
      foam = { 0.90, c * 0.45, near(25) },
      rose = { 0.80, c * 1.10, near(40) },
      gold = { 0.88, 0.085, lean(82, 0.6) },
      sage = { 0.82, 0.075, lean(150, 0.6) },
      love = { 0.69, 0.175, lean(22, 0.4) },
    }
  end

  -- "harmony": every role keeps its meaning and leans toward the wallpaper hue
  local c = clamp_c(p_C, 0.095, 0.135)
  return {
    love = { 0.72, 0.160, lean(20, 0.4) },
    rose = { 0.80, c, lean(50, 0.6) },
    gold = { 0.86, c, lean(88, 0.4) },
    sage = { 0.83, c, lean(148, 0.6) },
    foam = { 0.85, c * 0.80, lean(195, 1) },
    sky = { 0.82, c * 0.90, lean(232, 1) },
    pine = { 0.75, c * 1.05, lean(265, 1) },
    iris = { 0.78, c * 1.10, lean(308, 1) },
  }
end

function Theme.build_palette(m3)
  local preset = Theme.cfg.preset
  local mood = Theme.MOODS[Theme.cfg.mood] or Theme.MOODS.moon
  local t = Theme.cfg.tint

  local bg = (m3 and m3.background) or "#232136"
  local surface_low = (m3 and m3.surface_container) or "#2a273f"
  local surface_high = (m3 and m3.surface_container_high) or "#393552"
  local primary = (m3 and m3.primary) or "#c4a7e7"

  local bg_L = C.hex_to_oklch(bg) or 0.20
  local _, fg_C, fg_H = C.hex_to_oklch(m3 and m3.on_surface)
  local _, p_C, p_H = C.hex_to_oklch(primary)
  p_C, p_H = p_C or 0.08, p_H or 290
  fg_C, fg_H = fg_C or 0.015, fg_H or p_H

  local is_light = bg_L > 0.55

  local fg = C.oklch_to_hex(is_light and 0.28 or 0.93, math.min(fg_C * 0.5, 0.014), fg_H)
  local subtle = C.oklch_to_hex(is_light and 0.46 or 0.72, math.min(p_C * 0.25, 0.024), p_H)
  local muted = C.oklch_to_hex(is_light and 0.56 or 0.64, math.min(p_C * 0.25, 0.024), p_H)

  local acc = {
    bg = bg,
    surface_low = surface_low,
    surface_high = surface_high,
    primary = primary,
    fg = fg,
    subtle = subtle,
    muted = muted,
  }

  for name, spec in pairs(preset_specs(preset, p_C, p_H, t)) do
    local L = spec[1]
    if is_light then
      L = math.max(0.32, 1.08 - L)
    end
    L = math.max(0.20, math.min(0.92, L + mood.l_delta))
    acc[name] = C.oklch_to_hex(L, spec[2] * mood.c_scale, spec[3])
  end

  local base16 = {
    base00 = bg,
    base01 = surface_low,
    base02 = surface_high,
    base03 = muted,
    base04 = subtle,
    base05 = fg,
    base06 = C.oklch_to_hex(is_light and 0.22 or 0.96, 0.008, fg_H),
    base07 = C.oklch_to_hex(is_light and 0.16 or 0.98, 0.005, fg_H),
    base08 = acc.love,
    base09 = acc.rose,
    base0A = acc.gold,
    base0B = acc.sage,
    base0C = acc.foam,
    base0D = acc.pine,
    base0E = acc.iris,
    base0F = acc.sky,
  }

  return base16, acc
end

return Theme
