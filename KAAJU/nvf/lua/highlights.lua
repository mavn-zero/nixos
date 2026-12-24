local M = {}

local function clear_bg(group)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if not ok or next(hl) == nil then
    vim.api.nvim_set_hl(0, group, { bg = "NONE" })
    return
  end
  hl.bg = nil
  hl.ctermbg = nil
  vim.api.nvim_set_hl(0, group, hl)
end

function M.darken(hex_str, factor)
  if type(hex_str) ~= "string" then
    return hex_str
  end
  local r, g, b = hex_str:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then
    return hex_str
  end
  return string.format(
    "#%02x%02x%02x",
    math.floor(tonumber(r, 16) * factor),
    math.floor(tonumber(g, 16) * factor),
    math.floor(tonumber(b, 16) * factor)
  )
end

function M.fix_highlights(m3, acc)
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  local diag_err = vim.api.nvim_get_hl(0, { name = "DiagnosticError", link = false })
  local diag_warn = vim.api.nvim_get_hl(0, { name = "DiagnosticWarn", link = false })
  local mod_hl = vim.api.nvim_get_hl(0, { name = "Added", link = false })
  local accent = vim.api.nvim_get_hl(0, { name = "Function", link = false })

  -- accents follow the preset, so switching it recolors the UI too
  local primary = (acc and acc.iris) or (m3 and m3.primary) or accent.fg
  local on_primary = (acc and acc.bg) or normal.bg
  local tertiary = (acc and acc.gold) or diag_warn.fg
  local on_tertiary = on_primary
  local outline = (m3 and m3.outline) or comment.fg

  local primary_hex = type(primary) == "string" and primary or (primary and string.format("#%06x", primary))
  local outline_hex = type(outline) == "string" and outline or (outline and string.format("#%06x", outline))

  -- Active line number
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = primary, bold = true, bg = "NONE" })
  vim.api.nvim_set_hl(0, "CursorLine", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "CursorLineSign", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "CursorLineFold", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNr", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = comment.fg, bg = "NONE" })

  -- Yazi hovered bar on menus/trees/pickers
  local hovered = { fg = on_primary, bg = primary, bold = true }
  vim.api.nvim_set_hl(0, "NeoTreeCursorLine", hovered)
  vim.api.nvim_set_hl(0, "TelescopeSelection", hovered)
  vim.api.nvim_set_hl(0, "PmenuSel", hovered)
  vim.api.nvim_set_hl(0, "BlinkCmpMenuSelection", hovered)
  vim.api.nvim_set_hl(0, "QuickFixLine", hovered)

  -- Search & soft reference tint
  local ref_bg = (m3 and (m3.surface_container_highest or m3.surface_container_high))
    or (outline_hex and M.darken(outline_hex, 0.45))
    or "NONE"
  vim.api.nvim_set_hl(0, "Search", { fg = on_tertiary, bg = tertiary, bold = true })
  vim.api.nvim_set_hl(0, "IncSearch", hovered)
  vim.api.nvim_set_hl(0, "CurSearch", hovered)
  vim.api.nvim_set_hl(0, "Folded", { fg = comment.fg, italic = true, bg = "NONE" })
  vim.api.nvim_set_hl(0, "MatchParen", { fg = primary, bold = true, underline = true, bg = "NONE" })
  for _, group in ipairs({ "LspReferenceText", "LspReferenceRead", "IlluminatedWordText", "IlluminatedWordRead" }) do
    vim.api.nvim_set_hl(0, group, { bg = ref_bg })
  end
  for _, group in ipairs({ "LspReferenceWrite", "IlluminatedWordWrite" }) do
    vim.api.nvim_set_hl(0, group, { bg = ref_bg, underline = true, sp = primary })
  end

  -- Dim buffer strip & hidden +N indicator
  vim.api.nvim_set_hl(0, "LualineBufInactive", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveErr", { fg = diag_err.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveWarn", { fg = diag_warn.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveMod", { fg = mod_hl.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufDim", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufErr", { fg = diag_err.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufWarn", { fg = diag_warn.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufMod", { fg = mod_hl.fg, bg = "NONE" })

  -- Active indent scope (mini.indentscope)
  vim.api.nvim_set_hl(0, "MiniIndentscopeSymbol", { fg = primary, bg = "NONE" })

  -- Breadcrumb winbar
  vim.api.nvim_set_hl(0, "WinBar", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "WinBarNC", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "WinBarSep", { fg = comment.fg, bg = "NONE" })

  -- outline borders across core & plugins
  for _, border in ipairs({
    "WinSeparator",
    "FloatBorder",
    "TelescopeBorder",
    "TelescopePromptBorder",
    "BlinkCmpMenuBorder",
    "BlinkCmpDocBorder",
    "NeoTreeWinSeparator",
    "NeoTreeFloatBorder",
    "WhichKeyBorder",
  }) do
    vim.api.nvim_set_hl(0, border, { fg = outline, bg = "NONE" })
  end

  -- Transparent backgrounds across core and plugin windows
  for _, group in ipairs({
    "Normal",
    "NormalNC",
    "SignColumn",
    "FoldColumn",
    "EndOfBuffer",
    "NormalFloat",
    "TelescopeNormal",
    "Pmenu",
    "BlinkCmpMenu",
    "BlinkCmpDoc",
    "StatusLine",
    "StatusLineNC",
    "NeoTreeNormal",
    "NeoTreeNormalNC",
    "NeoTreeEndOfBuffer",
    "WhichKeyFloat",
    "NoiceMini",
  }) do
    clear_bg(group)
  end

  -- Visual selection
  local visual_bg = (primary_hex and M.darken(primary_hex, 0.32)) or "#3a2e2e"
  vim.api.nvim_set_hl(0, "Visual", { bg = visual_bg })
  vim.api.nvim_set_hl(0, "VisualNOS", { bg = visual_bg })

  -- Strip mini.base16's solid bg from DiagnosticSign* and Noice popups
  for _, group in ipairs({
    "DiagnosticSignError",
    "DiagnosticSignWarn",
    "DiagnosticSignInfo",
    "DiagnosticSignHint",
    "NoiceCmdline",
    "NoiceCmdlinePopup",
    "NoicePopup",
    "NoicePopupBorder",
    "NoiceConfirm",
    "NoiceConfirmBorder",
  }) do
    clear_bg(group)
  end

  vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", { fg = outline, bg = "NONE" })
  vim.api.nvim_set_hl(0, "NoiceCmdlinePopupTitle", { fg = outline, bg = "NONE" })
  vim.api.nvim_set_hl(0, "NoiceCmdlineIcon", { fg = primary, bg = "NONE" })
  vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorderSearch", { fg = primary, bg = "NONE" })
  vim.api.nvim_set_hl(0, "NoiceCmdlinePopupTitleSearch", { fg = primary, bg = "NONE" })
  vim.api.nvim_set_hl(0, "NoiceCmdlineIconSearch", { fg = primary, bg = "NONE" })
end

return M
