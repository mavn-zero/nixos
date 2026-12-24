local Theme = require("theme.syntax")
local fix_highlights = require("highlights").fix_highlights
local setup_lualine = require("statusline").setup_lualine

local augroup = vim.api.nvim_create_augroup("rice_theme", { clear = true })

do
  local current_m3 = nil
  local current_acc = nil
  local applying = false

  local function paint()
    setup_lualine(current_acc)
    fix_highlights(current_m3, current_acc)
    Theme.apply_overrides()
  end

  local function apply_theme(reload_user_cfg)
    if reload_user_cfg ~= false then
      Theme.load_user_cfg()
    end

    local m3 = nil
    if vim.fn.filereadable(Theme.paths.matugen) == 1 then
      local ok_pal, data = pcall(dofile, Theme.paths.matugen)
      if ok_pal and type(data) == "table" and type(data.m3) == "table" then
        m3 = data.m3
      end
    end

    local palette, acc = Theme.build_palette(m3)
    current_m3 = m3
    current_acc = acc

    local ok_b16, base16 = pcall(require, "mini.base16")
    if ok_b16 then
      applying = true
      pcall(base16.setup, { palette = palette, use_cterm = true })
      applying = false
    end

    Theme.apply_syntax(current_acc)
    paint()
    return m3 ~= nil
  end

  apply_theme(true)

  vim.api.nvim_create_autocmd("Signal", {
    group = augroup,
    pattern = "SIGUSR1",
    callback = function()
      vim.schedule(function()
        apply_theme(false) -- keep unsaved :ThemePreset/Mood/Tint
      end)
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = augroup,
    pattern = Theme.paths.user_cfg,
    callback = function()
      apply_theme(true)
      vim.notify("Reloaded theme from " .. Theme.paths.user_cfg, vim.log.levels.INFO)
    end,
  })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = augroup,
    callback = function()
      if applying or not current_acc then
        return
      end
      Theme.apply_syntax(current_acc)
      paint()
      if current_acc then
        Theme.apply_syntax(current_acc)
      end
      paint()
    end,
  })

  vim.api.nvim_create_user_command("MatugenReload", function()
    if not apply_theme(true) then
      vim.notify("Matugen palette not found at " .. Theme.paths.matugen .. " (using fallback)", vim.log.levels.WARN)
    end
  end, { desc = "Reload Matugen + live theme config" })

  vim.api.nvim_create_user_command("ThemePreset", function(opts)
    if not Theme.is_valid_preset(opts.args) then
      vim.notify("Usage: :ThemePreset " .. table.concat(Theme.preset_names(), "|"), vim.log.levels.WARN)
      return
    end
    Theme.cfg.preset = opts.args
    apply_theme(false)
  end, {
    nargs = 1,
    complete = function()
      return Theme.preset_names()
    end,
    desc = "Switch base palette preset live",
  })

  vim.api.nvim_create_user_command("ThemeMood", function(opts)
    if not Theme.MOODS[opts.args] then
      vim.notify("Usage: :ThemeMood soft|moon|vivid", vim.log.levels.WARN)
      return
    end
    Theme.cfg.mood = opts.args
    apply_theme(false)
  end, {
    nargs = 1,
    complete = function()
      return { "soft", "moon", "vivid" }
    end,
    desc = "Switch lightness/chroma mood live",
  })

  vim.api.nvim_create_user_command("ThemeTint", function(opts)
    local val = tonumber(opts.args)
    if not val or val < 0 or val > 1 then
      vim.notify("Usage: :ThemeTint <0.0 - 1.0>", vim.log.levels.WARN)
      return
    end
    Theme.cfg.tint = val
    apply_theme(false)
  end, { nargs = 1, desc = "Adjust wallpaper hue pull (0.0 to 1.0)" })

  vim.api.nvim_create_user_command("ThemeSave", function()
    Theme.save_user_cfg()
    vim.notify("Saved live theme settings to " .. Theme.paths.user_cfg, vim.log.levels.INFO)
  end, { desc = "Persist current preset/mood/tint without Nix rebuild" })

  vim.api.nvim_create_user_command("ThemeEdit", function()
    if vim.fn.filereadable(Theme.paths.user_cfg) ~= 1 then
      Theme.save_user_cfg()
    end
    vim.cmd("vsplit " .. vim.fn.fnameescape(Theme.paths.user_cfg))
  end, { desc = "Open mutable theme config (auto-reloads on save)" })

  vim.api.nvim_create_user_command("ThemeDebug", function()
    if not current_acc then
      return
    end
    local a = current_acc
    vim.notify(
      table.concat({
        string.format(
          "preset=%s mood=%s tint=%.2f primary=%s",
          Theme.cfg.preset,
          Theme.cfg.mood,
          Theme.cfg.tint,
          a.primary
        ),
        string.format("fg=%s subtle=%s muted=%s", a.fg, a.subtle, a.muted),
        string.format("love=%s rose=%s gold=%s sage=%s", a.love, a.rose, a.gold, a.sage),
        string.format("foam=%s pine=%s sky=%s iris=%s", a.foam, a.pine, a.sky, a.iris),
      }, "\n"),
      vim.log.levels.INFO
    )
  end, { desc = "Print active theme palette" })
end
