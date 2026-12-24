local Theme = {}

do
  local function hex_to_rgb(hex)
    if type(hex) ~= "string" then
      return nil
    end
    local r, g, b = hex:match("^#?(%x%x)(%x%x)(%x%x)$")
    if not r then
      return nil
    end
    return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
  end

  local function rgb_to_hex(r, g, b)
    local function clamp(x)
      return math.max(0, math.min(255, math.floor(x + 0.5)))
    end
    return string.format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
  end

  local function srgb_to_linear(c)
    c = math.max(0, math.min(1, c))
    if c <= 0.04045 then
      return c / 12.92
    end
    return ((c + 0.055) / 1.055) ^ 2.4
  end

  local function linear_to_srgb(c)
    c = math.max(0, math.min(1, c))
    if c <= 0.0031308 then
      return 12.92 * c
    end
    return 1.055 * (c ^ (1 / 2.4)) - 0.055
  end

  local function hex_to_oklch(hex)
    local ri, gi, bi = hex_to_rgb(hex)
    if not ri then
      return nil
    end
    local r = srgb_to_linear(ri / 255)
    local g = srgb_to_linear(gi / 255)
    local b = srgb_to_linear(bi / 255)

    local l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    local m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    local s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b

    local l_ = math.max(0, l) ^ (1 / 3)
    local m_ = math.max(0, m) ^ (1 / 3)
    local s_ = math.max(0, s) ^ (1 / 3)

    local L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
    local a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
    local b_ = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_

    local C = math.sqrt(a * a + b_ * b_)
    local H = (math.atan2(b_, a) * (180 / math.pi)) % 360
    return L, C, H
  end

  local function oklch_to_linear_rgb(L, C, H)
    local rad = math.rad(H)
    local a = C * math.cos(rad)
    local b = C * math.sin(rad)

    local l_ = L + 0.3963377774 * a + 0.2158037573 * b
    local m_ = L - 0.1055613458 * a - 0.0638541728 * b
    local s_ = L - 0.0894841775 * a - 1.2914855480 * b

    local l = l_ * l_ * l_
    local m = m_ * m_ * m_
    local s = s_ * s_ * s_

    local r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
    local g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
    local bl = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    return r, g, bl
  end

  local function in_gamut(r, g, b)
    return r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1
  end

  local function oklch_to_hex(L, C, H)
    L = math.max(0, math.min(1, L))
    C = math.max(0, C)
    local r, g, b = oklch_to_linear_rgb(L, C, H)
    if not in_gamut(r, g, b) then
      local lo, hi = 0, C
      for _ = 1, 14 do
        local mid = (lo + hi) * 0.5
        local mr, mg, mb = oklch_to_linear_rgb(L, mid, H)
        if in_gamut(mr, mg, mb) then
          lo = mid
        else
          hi = mid
        end
      end
      r, g, b = oklch_to_linear_rgb(L, lo, H)
    end
    return rgb_to_hex(linear_to_srgb(r) * 255, linear_to_srgb(g) * 255, linear_to_srgb(b) * 255)
  end

  -- Shortest-arc hue pull toward wallpaper primary
  local function harmonize_hue(h, anchor_h, anchor_c, strength)
    if strength <= 0 or anchor_c < 0.03 then
      return h
    end
    local diff = ((anchor_h - h + 540) % 360) - 180
    local max_shift = math.min(45, 30 * strength)
    local shift = math.max(-max_shift, math.min(max_shift, diff * 0.35 * strength))
    return (h + shift) % 360
  end

  Theme.color = {
    hex_to_oklch = hex_to_oklch,
    oklch_to_hex = oklch_to_hex,
    harmonize_hue = harmonize_hue,
  }
end

return Theme
