-- Helper: strip background from a highlight group while keeping the theme's fg color
local function clear_bg(group)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  hl.bg = nil
  vim.api.nvim_set_hl(0, group, hl)
end

-- 1. Dynamic highlights (zero hardcoded hex colors)
local function fix_highlights()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })

  -- Active line number = theme's primary text (bold); inactive = theme's comment color
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = normal.fg, bold = true, bg = "NONE" })
  vim.api.nvim_set_hl(0, "CursorLine", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNr", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = comment.fg, bg = "NONE" })

  -- Keep theme's border/text colors, just make backgrounds transparent
  for _, group in ipairs({
    "NormalFloat",
    "FloatBorder",
    "TelescopeNormal",
    "TelescopeBorder",
    "TelescopePromptBorder",
    "Pmenu",
  }) do
    clear_bg(group)
  end
end

local pill_left = vim.fn.nr2char(0xe0b6)
local pill_right = vim.fn.nr2char(0xe0b4)
local icon_mod = " " .. vim.fn.nr2char(0x25cf)
local icon_ro = " " .. vim.fn.nr2char(0xf023)
local icon_err = vim.fn.nr2char(0xf057) .. " "
local icon_warn = vim.fn.nr2char(0xf071) .. " "

local function setup_lualine()
  local ok, lualine = pcall(require, "lualine")
  if not ok then
    vim.notify("lualine failed to load in nvfrice.lua", vim.log.levels.WARN)
    return
  end

  -- Reload lualine's auto theme fresh so it reflects any theme change
  package.loaded["lualine.themes.auto"] = nil
  local auto_theme = require("lualine.themes.auto")
  for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "inactive" }) do
    if auto_theme[mode] then
      if auto_theme[mode].b then
        auto_theme[mode].b.bg = "NONE"
      end
      if auto_theme[mode].c then
        auto_theme[mode].c.bg = "NONE"
      end
    end
  end

  lualine.setup({
    options = {
      theme = auto_theme,
      globalstatus = true,
      component_separators = "",
      section_separators = { left = "", right = "" },
    },
    sections = {
      lualine_a = {
        {
          "mode",
          fmt = function(str)
            return str:sub(1, 3)
          end,
          separator = { left = pill_left, right = pill_right },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_b = {
        {
          "filename",
          file_status = true,
          symbols = {
            modified = icon_mod,
            readonly = icon_ro,
            unnamed = "[No Name]",
          },
          padding = { left = 2, right = 1 },
        },
      },
      lualine_c = {
        {
          function()
            local reg = vim.fn.reg_recording()
            return reg ~= "" and ("REC @" .. reg) or ""
          end,
          color = "DiagnosticError",
        },
      },
      lualine_x = {
        {
          "diagnostics",
          sources = { "nvim_diagnostic" },
          sections = { "error", "warn" },
          symbols = { error = icon_err, warn = icon_warn },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_y = {
        {
          "progress",
          padding = { left = 1, right = 2 },
        },
      },
      lualine_z = {
        {
          function()
            return vim.fn.line(".") .. "/" .. vim.fn.line("$")
          end,
          separator = { left = pill_left, right = pill_right },
          padding = { left = 1, right = 1 },
        },
      },
    },
  })
end

vim.schedule(function()
  fix_highlights()
  setup_lualine()
end)

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    fix_highlights()
    setup_lualine()
  end,
})
