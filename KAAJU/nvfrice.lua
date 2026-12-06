-- Helper: strip background from a highlight group while keeping the theme's fg color
local function clear_bg(group)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if not ok or next(hl) == nil then
    return
  end
  hl.bg = nil
  vim.api.nvim_set_hl(0, group, hl)
end

-- 1. Dynamic highlights (zero hardcoded hex colors)
local function fix_highlights()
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

  -- Inactive buffer highlights (italic, transparent, colored by state)
  vim.api.nvim_set_hl(0, "LualineBufInactive", { fg = comment.fg, bg = "NONE", italic = true })
  vim.api.nvim_set_hl(0, "LualineBufInactiveErr", { fg = diag_err.fg, bg = "NONE", italic = true })
  vim.api.nvim_set_hl(0, "LualineBufInactiveWarn", { fg = diag_warn.fg, bg = "NONE", italic = true })
  vim.api.nvim_set_hl(0, "LualineBufInactiveMod", { fg = mod_green.fg, bg = "NONE", italic = true })

  -- Hidden +N indicator highlights (no bold)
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

-- 2. Yazi-inspired Lualine inheriting your active theme's colors
local pill_left = vim.fn.nr2char(0xe0b6)
local pill_right = vim.fn.nr2char(0xe0b4)
local icon_ro = " " .. vim.fn.nr2char(0xf023)
local icon_err = vim.fn.nr2char(0xf057) .. " "
local icon_warn = vim.fn.nr2char(0xf071) .. " "

-- A literal % in a file name would be read as statusline syntax
local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

local function current_mode_key()
  local m = vim.api.nvim_get_mode().mode
  if m:sub(1, 1) == "i" then
    return "insert"
  elseif m == "v" or m == "V" or m == "\22" then
    return "visual"
  elseif m:sub(1, 1) == "R" then
    return "replace"
  elseif m:sub(1, 1) == "c" then
    return "command"
  elseif m:sub(1, 1) == "t" then
    return "terminal"
  end
  return "normal"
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

-- Last listed buffer you were in, so the pill doesn't jump to the first buffer
-- whenever focus is in neo-tree, a terminal, help, etc.
local last_listed

local function render_status_buffers()
  local listed = vim.fn.getbufinfo({ buflisted = 1 })
  if #listed == 0 then
    return ""
  end

  local ok_icons, devicons = pcall(require, "nvim-web-devicons")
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

  local active_hls = {
    err = "%#LualineBufActiveErr#",
    warn = "%#LualineBufActiveWarn#",
    mod = "%#LualineBufActiveMod#",
    clean = "%#LualineBufActive#",
  }

  local inactive_hls = {
    err = "%#LualineBufInactiveErr#",
    warn = "%#LualineBufInactiveWarn#",
    mod = "%#LualineBufInactiveMod#",
    clean = "%#LualineBufInactive#",
  }

  local function format_buf(buf, is_cur)
    local bufnr = buf.bufnr
    local full_name = vim.fn.fnamemodify(buf.name, ":t")
    local name = full_name ~= "" and full_name or "[No Name]"

    if not is_cur and vim.fn.strdisplaywidth(name) > 14 then
      name = vim.fn.strcharpart(name, 0, 13) .. "…"
    end

    local icon = ""
    if is_cur and ok_icons and full_name ~= "" then
      local ext = vim.fn.fnamemodify(full_name, ":e")
      local ic = devicons.get_icon(full_name, ext, { default = true })
      if ic then
        icon = ic .. " "
      end
    end

    local ro = vim.bo[bufnr].readonly and icon_ro or ""
    local state = buf_state(bufnr)
    local shown_name = esc(name)

    if is_cur then
      local merge_cap = "%#LualineModeToBuf_" .. current_mode_key() .. "#" .. pill_right
      local text = merge_cap
        .. active_hls[state]
        .. " "
        .. icon
        .. shown_name
        .. ro
        .. " %#LualineBufActiveCap#"
        .. pill_right
      return text, vim.fn.strdisplaywidth(icon .. name .. ro) + 4
    else
      local text = inactive_hls[state] .. shown_name .. ro
      return text, vim.fn.strdisplaywidth(name .. ro)
    end
  end

  -- 1. Pinned active buffer (merged with mode pill)
  local active_text, used = format_buf(listed[cur_idx], true)
  local visible = { active_text }

  -- 2. Rotating strip of up to 4 inactive buffers
  local max_others = 4
  local max_width = math.max(20, vim.o.columns - 38)
  local sep = "  "
  local sep_w = 2
  local total_others = #listed - 1
  local shown = 0

  for offset = 1, total_others do
    if shown >= max_others then
      break
    end
    local idx = ((cur_idx - 1 + offset) % #listed) + 1
    local text, w = format_buf(listed[idx], false)
    local will_have_more = (shown + 1) < total_others
    local reserve = will_have_more and 5 or 0

    if used + sep_w + w + reserve <= max_width then
      table.insert(visible, text)
      used = used + sep_w + w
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

    suffix = "  " .. hl .. "+" .. hidden
  end

  return table.concat(visible, sep) .. suffix
end

local function setup_lualine()
  local ok, lualine = pcall(require, "lualine")
  if not ok then
    vim.notify("lualine failed to load in nvfrice.lua", vim.log.levels.WARN)
    return
  end

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local diag_err = vim.api.nvim_get_hl(0, { name = "DiagnosticError", link = false })
  local diag_warn = vim.api.nvim_get_hl(0, { name = "DiagnosticWarn", link = false })
  local mod_green = vim.api.nvim_get_hl(0, { name = "String", link = false })

  -- Reload lualine's auto theme fresh so it reflects any theme change
  package.loaded["lualine.themes.auto"] = nil
  local auto_theme = require("lualine.themes.auto")

  -- Grab the theme's secondary surface color before clearing b.bg
  local surface_bg = (auto_theme.normal and auto_theme.normal.b and auto_theme.normal.b.bg) or "NONE"
  vim.api.nvim_set_hl(0, "LualineBufActive", { fg = normal.fg, bg = surface_bg, bold = true })
  vim.api.nvim_set_hl(0, "LualineBufActiveErr", { fg = diag_err.fg, bg = surface_bg, bold = true })
  vim.api.nvim_set_hl(0, "LualineBufActiveWarn", { fg = diag_warn.fg, bg = surface_bg, bold = true })
  vim.api.nvim_set_hl(0, "LualineBufActiveMod", { fg = mod_green.fg, bg = surface_bg, bold = true })
  vim.api.nvim_set_hl(0, "LualineBufActiveCap", { fg = surface_bg, bg = "NONE" })

  -- Create seamless mode -> active buffer transition caps for each mode
  for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal" }) do
    local mode_bg = (auto_theme[mode] and auto_theme[mode].a and auto_theme[mode].a.bg) or surface_bg
    vim.api.nvim_set_hl(0, "LualineModeToBuf_" .. mode, { fg = mode_bg, bg = surface_bg })
  end

  -- "terminal" added: without it the b/c sections keep a background in terminal buffers
  for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal", "inactive" }) do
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
          separator = { left = pill_left, right = "" },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_b = {
        {
          render_status_buffers,
          padding = { left = 0, right = 0 },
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
