local M = {}
local icon_hl_cache = {}

function M.reset_icons()
  icon_hl_cache = {}
end

local pill_left = vim.fn.nr2char(0xe0b6)
local pill_right = vim.fn.nr2char(0xe0b4)
local icon_ro = " " .. vim.fn.nr2char(0xf023)
local icon_mod = " " .. vim.fn.nr2char(0x25cf)
local icon_err = vim.fn.nr2char(0xf057) .. " "
local icon_warn = vim.fn.nr2char(0xf071) .. " "

local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

local pill_surface = "NONE"

local function icon_hl(color)
  local key = color:gsub("#", "")
  local name = "LualineIcon_" .. key
  if not icon_hl_cache[name] then
    vim.api.nvim_set_hl(0, name, { fg = color, bg = pill_surface })
    icon_hl_cache[name] = true
  end
  return "%#" .. name .. "#"
end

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

local function render_search_count()
  if vim.v.hlsearch == 0 then
    return ""
  end
  local ok, res = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 250 })
  if not ok or not res or res.total == 0 then
    return ""
  end
  local total = res.incomplete == 1 and "?" or (res.total > res.maxcount and (res.maxcount .. "+") or res.total)
  return string.format("%d/%s", res.current, total)
end

function M.setup_lualine(acc)
  local ok, lualine = pcall(require, "lualine")
  if not ok then
    vim.notify("lualine failed to load", vim.log.levels.WARN)
    return
  end

  pill_surface = acc.surface_high
  local c = { fg = acc.subtle, bg = "NONE" }
  local function mode(color)
    return {
      a = { fg = acc.bg, bg = color, gui = "bold" },
      b = { fg = acc.fg, bg = pill_surface },
      c = c,
    }
  end
  local theme = {
    normal = mode(acc.iris),
    insert = mode(acc.sage),
    visual = mode(acc.gold),
    replace = mode(acc.love),
    command = mode(acc.rose),
    terminal = mode(acc.foam),
    inactive = mode(acc.surface_high),
  }
  theme.inactive.a.fg = acc.muted

  M.reset_icons()

  lualine.setup({
    options = {
      theme = theme,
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
        {
          render_search_count,
          color = "Normal",
          padding = { left = 0, right = 1 },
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

  vim.api.nvim_set_hl(0, "LualineBufPillText", { fg = acc.fg, bg = pill_surface })
  vim.api.nvim_set_hl(0, "LualineBufPillMod", { fg = acc.sage, bg = pill_surface })
  vim.cmd("redrawstatus!")
end

return M
