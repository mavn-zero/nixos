local augroup = vim.api.nvim_create_augroup("rice_autocmds", { clear = true })

-- Coalesce burst LSP diagnostics into one statusline refresh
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

-- Flash yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    (vim.hl or vim.highlight).on_yank({ timeout = 150 })
  end,
})

-- q closes throwaway windows (leave alpha, neo-tree, Trouble, toggleterm to their own q)
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "help", "qf", "man", "checkhealth", "oil" },
  callback = function(ev)
    vim.keymap.set("n", "q", function()
      if vim.bo[ev.buf].filetype == "oil" then
        require("oil").close()
      elseif not pcall(vim.cmd.close) then
        vim.cmd.bdelete() -- it was the last window
      end
    end, { buffer = ev.buf, silent = true, desc = "Close Window" })
  end,
})

-- Disable mini.indentscope in non-code UI buffers
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "alpha", "help", "neo-tree", "oil", "qf", "Trouble", "trouble", "toggleterm" },
  callback = function()
    vim.b.miniindentscope_disable = true
  end,
})

-- Jump back to your last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "gitcommit" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Notify when VimTeX continuous compiler starts, stops, or fails
vim.api.nvim_create_autocmd("User", {
  group = augroup,
  pattern = "VimtexEventCompileStarted",
  callback = function()
    vim.notify("VimTeX: continuous compiler started", vim.log.levels.INFO)
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = augroup,
  pattern = "VimtexEventCompileStopped",
  callback = function()
    vim.notify("VimTeX: continuous compiler stopped", vim.log.levels.INFO)
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = augroup,
  pattern = "VimtexEventCompileFailed",
  callback = function()
    vim.notify("VimTeX: compile failed (\\le for errors)", vim.log.levels.ERROR)
  end,
})
