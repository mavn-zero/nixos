-- Helper: strip background from a highlight group while keeping the theme's fg color
local function clear_bg(group)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if not ok or next(hl) == nil then
    return
  end
  hl.bg = nil
  vim.api.nvim_set_hl(0, group, hl)
end

-- Helper: darken a #rrggbb hex string by a factor (0.0 = black, 1.0 = unchanged)
local function darken(hex_str, factor)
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

local icon_hl_cache = {}

-- 1. Dynamic highlights (zero hardcoded hex colors)
local function fix_highlights()
  for k in pairs(icon_hl_cache) do
    icon_hl_cache[k] = nil
  end
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  local diag_err = vim.api.nvim_get_hl(0, { name = "DiagnosticError", link = false })
  local diag_warn = vim.api.nvim_get_hl(0, { name = "DiagnosticWarn", link = false })
  local mod_green = vim.api.nvim_get_hl(0, { name = "String", link = false })

  -- Active line number = theme's primary text (bold); inactive = theme's comment color
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = normal.fg, bold = true, bg = "NONE" })
  vim.api.nvim_set_hl(0, "CursorLine", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNr", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = comment.fg, bg = "NONE" })

  -- Other-buffers strip: plain upright text, no backgrounds.
  -- Dim, colored by state (error / warn / modified)
  vim.api.nvim_set_hl(0, "LualineBufInactive", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveErr", { fg = diag_err.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveWarn", { fg = diag_warn.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufInactiveMod", { fg = mod_green.fg, bg = "NONE" })

  -- Hidden +N indicator
  vim.api.nvim_set_hl(0, "LualineBufDim", { fg = comment.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufErr", { fg = diag_err.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufWarn", { fg = diag_warn.fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "LualineBufMod", { fg = mod_green.fg, bg = "NONE" })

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

-- 2. Yazi-style Lualine: [mode | active file] pill left, [percent | position] pill right,
--    other buffers and diagnostics as plain text in between
local pill_left = vim.fn.nr2char(0xe0b6)
local pill_right = vim.fn.nr2char(0xe0b4)
local icon_ro = " " .. vim.fn.nr2char(0xf023)
local icon_mod = " " .. vim.fn.nr2char(0x25cf)
local icon_err = vim.fn.nr2char(0xf057) .. " "
local icon_warn = vim.fn.nr2char(0xf071) .. " "

-- A literal % in a file name would be read as statusline syntax
local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

-- Background of the dark half of the pills (set in setup_lualine from the theme)
local pill_surface = "NONE"

-- Statusline fragment that colors a file icon with its own devicon color
-- (drawn on the pill's dark half, so it needs that background)
local function icon_hl(color)
  local key = color:gsub("#", "")
  local name = "LualineIcon_" .. key
  if not icon_hl_cache[name] then
    vim.api.nvim_set_hl(0, name, { fg = color, bg = pill_surface })
    icon_hl_cache[name] = true
  end
  return "%#" .. name .. "#"
end

-- One diagnostic.count() call instead of two diagnostic.get() calls per buffer per redraw
local function buf_state(bufnr)
  local counts = vim.diagnostic.count(bufnr)
  if (counts[vim.diagnostic.severity.ERROR] or 0) > 0 then
    return "err"
  elseif (counts[vim.diagnostic.severity.WARN] or 0) > 0 then
    return "warn"
  elseif vim.bo[bufnr].modified then
    return "mod"
  end
  return "clean"
end

-- Last listed buffer you were in, so the pill doesn't jump to another buffer
-- whenever focus is in neo-tree, a terminal, help, etc.
local last_listed

local function buffer_context()
  local listed = vim.fn.getbufinfo({ buflisted = 1 })
  if #listed == 0 then
    return nil
  end

  local current = vim.api.nvim_get_current_buf()
  if vim.fn.buflisted(current) == 1 then
    last_listed = current
  elseif last_listed and vim.fn.buflisted(last_listed) == 1 then
    current = last_listed
  end

  local cur_idx = 1
  for i, buf in ipairs(listed) do
    if buf.bufnr == current then
      cur_idx = i
      break
    end
  end
  return listed, cur_idx
end

local function file_name(buf, max)
  local full = vim.fn.fnamemodify(buf.name, ":t")
  local name = full ~= "" and full or "[No Name]"
  if vim.fn.strdisplaywidth(name) > max then
    name = vim.fn.strcharpart(name, 0, max - 1) .. "…"
  end
  return name, full
end

-- Dark half of the left pill: icon + active file name (+ read-only / modified marks)
local function render_active_buffer()
  local listed, cur_idx = buffer_context()
  if not listed then
    return "%#LualineBufPillText#nvim"
  end

  local buf = listed[cur_idx]
  local name, full = file_name(buf, 30)

  local icon = ""
  local ok_icons, devicons = pcall(require, "nvim-web-devicons")
  if ok_icons and full ~= "" then
    local ext = vim.fn.fnamemodify(full, ":e")
    local ic, color = devicons.get_icon_color(full, ext, { default = true })
    if ic then
      icon = (color and icon_hl(color) or "") .. ic .. " "
    end
  end

  local ro = vim.bo[buf.bufnr].readonly and icon_ro or ""
  local mod = vim.bo[buf.bufnr].modified and ("%#LualineBufPillMod#" .. icon_mod) or ""
  return icon .. "%#LualineBufPillText#" .. esc(name) .. ro .. mod
end

-- Plain-text strip of the other open buffers (empty when only one file is open)
local function render_other_buffers()
  local listed, cur_idx = buffer_context()
  if not listed or #listed < 2 then
    return ""
  end

  local inactive_hls = {
    err = "%#LualineBufInactiveErr#",
    warn = "%#LualineBufInactiveWarn#",
    mod = "%#LualineBufInactiveMod#",
    clean = "%#LualineBufInactive#",
  }

  -- Rough room left between the left pill and the right-hand items
  local active_name = file_name(listed[cur_idx], 30)
  local left_used = 6 + vim.fn.strdisplaywidth(active_name) + 8
  local max_width = vim.o.columns - left_used - 36

  local visible = {}
  local used = 0
  local sep = "  "
  local sep_w = 2
  local max_others = 4
  local total_others = #listed - 1
  local shown = 0

  for offset = 1, total_others do
    if shown >= max_others then
      break
    end
    local idx = ((cur_idx - 1 + offset) % #listed) + 1
    local buf = listed[idx]
    local name = file_name(buf, 14)
    local ro = vim.bo[buf.bufnr].readonly and icon_ro or ""
    local w = vim.fn.strdisplaywidth(name .. ro) + (shown > 0 and sep_w or 0)
    local reserve = ((shown + 1) < total_others) and 5 or 0

    if used + w + reserve <= max_width then
      table.insert(visible, inactive_hls[buf_state(buf.bufnr)] .. esc(name) .. ro)
      used = used + w
      shown = shown + 1
    else
      break
    end
  end

  local hidden = total_others - shown
  local suffix = ""
  if hidden > 0 then
    local has_err, has_warn, has_mod = false, false, false
    for offset = shown + 1, total_others do
      local idx = ((cur_idx - 1 + offset) % #listed) + 1
      local state = buf_state(listed[idx].bufnr)
      if state == "err" then
        has_err = true
      elseif state == "warn" then
        has_warn = true
      elseif state == "mod" then
        has_mod = true
      end
    end

    local hl
    if has_err then
      hl = "%#LualineBufErr#"
    elseif has_warn then
      hl = "%#LualineBufWarn#"
    elseif has_mod then
      hl = "%#LualineBufMod#"
    else
      hl = "%#LualineBufDim#"
    end

    suffix = (#visible > 0 and sep or "") .. hl .. "+" .. hidden
  end

  return table.concat(visible, sep) .. suffix
end

local function setup_lualine()
  local ok, lualine = pcall(require, "lualine")
  if not ok then
    vim.notify("lualine failed to load in nvfrice.lua", vim.log.levels.WARN)
    return
  end

  -- Reload lualine's auto theme fresh so it reflects any theme change
  package.loaded["lualine.themes.auto"] = nil
  local auto_theme = require("lualine.themes.auto")

  local function hex(n)
    return n and string.format("#%06x", n) or nil
  end

  -- Dark half of the pills: darken the theme's secondary surface color
  local surface = auto_theme.normal and auto_theme.normal.b and auto_theme.normal.b.bg
  if not surface or surface == "NONE" then
    surface = hex(vim.api.nvim_get_hl(0, { name = "Visual", link = false }).bg)
  end
  pill_surface = surface and darken(surface, 0.55) or "NONE"
  for k in pairs(icon_hl_cache) do
    icon_hl_cache[k] = nil
  end

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  vim.api.nvim_set_hl(0, "LualineBufPillText", { fg = normal.fg, bg = pill_surface })
  vim.api.nvim_set_hl(0, "LualineBufPillMod", { fg = normal.fg, bg = pill_surface })

  -- b = dark half of the pills, c (other buffers, diagnostics) stays transparent in every mode
  for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal", "inactive" }) do
    if auto_theme[mode] then
      if auto_theme[mode].b then
        auto_theme[mode].b.bg = pill_surface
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
          render_active_buffer,
          separator = { right = pill_right },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_c = {
        {
          render_other_buffers,
          padding = { left = 1, right = 0 },
        },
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
          separator = { left = pill_left },
          padding = { left = 1, right = 1 },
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

local augroup = vim.api.nvim_create_augroup("nvfrice", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = augroup,
  callback = function()
    fix_highlights()
    setup_lualine()
  end,
})

-- LSPs can publish diagnostics in bursts; coalesce them into one statusline refresh
local refresh_pending = false
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  group = augroup,
  callback = function()
    if refresh_pending then
      return
    end
    refresh_pending = true
    vim.defer_fn(function()
      refresh_pending = false
      local ok, lualine = pcall(require, "lualine")
      if ok then
        lualine.refresh({ place = { "statusline" } })
      end
    end, 50)
  end,
})

-- Flash the text you just yanked
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    (vim.hl or vim.highlight).on_yank({ timeout = 150 })
  end,
})

-- q closes throwaway windows
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "help", "qf", "man", "checkhealth", "notify" },
  callback = function(ev)
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true, desc = "Close Window" })
  end,
})

-- buffer delete: keeps your window layout (neo-tree etc.) instead of
-- closing the window, and asks before throwing away unsaved changes
local function smart_bufdelete()
  local buf = vim.api.nvim_get_current_buf()

  if vim.bo[buf].modified then
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
    local choice =
      vim.fn.confirm(("Save changes to %s?"):format(name ~= "" and name or "[No Name]"), "&Yes\n&No\n&Cancel")
    if choice == 1 then
      vim.cmd("write")
    elseif choice ~= 2 then
      return
    end
  end

  -- Prefer the alternate buffer, otherwise any other listed one
  local target
  local alt = vim.fn.bufnr("#")
  if alt > 0 and alt ~= buf and vim.fn.buflisted(alt) == 1 then
    target = alt
  else
    for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if b.bufnr ~= buf then
        target = b.bufnr
        break
      end
    end
  end

  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_call(win, function()
      if target then
        vim.cmd("buffer " .. target)
      else
        vim.cmd("enew")
      end
    end)
  end

  if vim.api.nvim_buf_is_valid(buf) then
    vim.cmd("bdelete! " .. buf)
  end
end

vim.keymap.set("n", "<leader>bd", smart_bufdelete, { silent = true, desc = "Close Current Buffer" })
