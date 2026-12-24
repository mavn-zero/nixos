local function open_cheatsheet()
  local path = vim.api.nvim_get_runtime_file("CHEATSHEET.md", false)[1]
  if not path then
    vim.notify("CHEATSHEET.md not found on runtimepath", vim.log.levels.WARN)
    return
  end

  local lines = vim.fn.readfile(path)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local width = math.min(100, math.floor(vim.o.columns * 0.82))
  local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.82))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " NVF Cheatsheet (q to close) ",
    title_pos = "center",
  })

  vim.wo[win].wrap = true
  vim.wo[win].conceallevel = 2
  vim.wo[win].concealcursor = "nvc"
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = buf, silent = true })
end

vim.api.nvim_create_user_command("Cheatsheet", open_cheatsheet, { desc = "Open NVF Cheatsheet" })
vim.keymap.set("n", "<leader>?", open_cheatsheet, { silent = true, desc = "NVF Cheatsheet" })
